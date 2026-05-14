;;; ============================================================
;;; OLIMPO.lsp - Comando principal do plugin OLIMPO
;;; Olimpo Real Estate - Sao Paulo
;;; Insercao parametrica de layouts corporativos em AutoCAD
;;; ============================================================

(vl-load-com)

;;; --- Caminho base do plugin (diretorio onde este arquivo esta) ---
(if (findfile "OLIMPO.lsp")
  (setq *olimpo-path* (vl-filename-directory (findfile "OLIMPO.lsp")))
  (setq *olimpo-path* ".")
)

;;; --- Carrega um arquivo do plugin, com aviso se nao encontrado ---
(defun olimpo-load-file (subpath / fullpath)
  (setq fullpath (strcat *olimpo-path* "/" subpath))
  (if (findfile fullpath)
    (load fullpath)
    (princ (strcat "\n[OLIMPO] AVISO: arquivo nao encontrado -> " fullpath))
  )
)

;;; --- Carrega bibliotecas auxiliares e layouts ---
(olimpo-load-file "lib/INSERTML.lsp")
(olimpo-load-file "lib/MLTEXT.lsp")
(olimpo-load-file "layouts/COPA.lsp")
(olimpo-load-file "layouts/BANHEIRO.lsp")
(olimpo-load-file "layouts/REUNIAO.lsp")
(olimpo-load-file "layouts/ESPERA.lsp")
(olimpo-load-file "layouts/OPERACAO.lsp")

;;; ------------------------------------------------------------
;;; Comando principal: abre a janela DCL de selecao de tipologia
;;; ------------------------------------------------------------
(defun c:OLIMPO ( / dcl_id tipologia)
  (setq dcl_id (load_dialog (strcat *olimpo-path* "/OLIMPO.dcl")))
  (if (or (not dcl_id) (< dcl_id 0))
    (progn
      (princ "\n[OLIMPO] ERRO: nao foi possivel carregar OLIMPO.dcl")
      (exit)
    )
  )
  (if (not (new_dialog "olimpo_main" dcl_id))
    (progn
      (unload_dialog dcl_id)
      (princ "\n[OLIMPO] ERRO: nao foi possivel inicializar a janela")
      (exit)
    )
  )

  (setq tipologia nil)

  ;; Botoes de tipologia: cada um fixa o nome e fecha o dialogo
  (action_tile "btn_copa"     "(setq tipologia \"COPA\")     (done_dialog 1)")
  (action_tile "btn_banheiro" "(setq tipologia \"BANHEIRO\") (done_dialog 1)")
  (action_tile "btn_reuniao"  "(setq tipologia \"REUNIAO\")  (done_dialog 1)")
  (action_tile "btn_espera"   "(setq tipologia \"ESPERA\")   (done_dialog 1)")
  (action_tile "btn_operacao" "(setq tipologia \"OPERACAO\") (done_dialog 1)")
  (action_tile "cancel"       "(done_dialog 0)")

  (start_dialog)
  (unload_dialog dcl_id)

  ;; Apos fechar o dialogo, executa a tipologia escolhida
  (if tipologia
    (olimpo-executar-tipologia tipologia)
    (princ "\n[OLIMPO] Cancelado pelo usuario.")
  )
  (princ)
)

;;; ------------------------------------------------------------
;;; Fluxo FASE 1: polyline -> bbox -> orientacao -> insercao
;;; (FASE 2 substituira a pergunta de orientacao pelo grread)
;;; ------------------------------------------------------------
(defun olimpo-executar-tipologia (tipologia / pl bbox dims orient)
  (princ (strcat "\n[OLIMPO] Tipologia selecionada: " tipologia))

  ;; 1. Polyline fechada do ambiente
  (setq pl (olimpo-selecionar-polyline))
  (if (not pl)
    (progn (princ "\n[OLIMPO] Polyline invalida. Operacao cancelada.") (exit))
  )

  ;; 2. Bounding box -> largura (X) e profundidade (Y)
  (setq bbox (olimpo-bbox pl))
  (setq dims (list (- (car  (cadr bbox)) (car  (car bbox)))
                   (- (cadr (cadr bbox)) (cadr (car bbox)))))
  (princ (strcat "\n[OLIMPO] Dimensoes do ambiente: "
                 (rtos (car  dims) 2 2) " x "
                 (rtos (cadr dims) 2 2)))

  ;; 3. Orientacao da parede principal (FASE 1 - substituida pelo grread na FASE 2)
  (setq orient (olimpo-perguntar-orientacao))
  (princ (strcat "\n[OLIMPO] Orientacao: " orient))

  ;; 4. Despacha para o handler da tipologia
  (cond
    ((= tipologia "COPA")     (olimpo-copa     bbox dims orient))
    ((= tipologia "BANHEIRO") (olimpo-banheiro bbox dims orient))
    ((= tipologia "REUNIAO")  (olimpo-reuniao  bbox dims orient))
    ((= tipologia "ESPERA")   (olimpo-espera   bbox dims orient))
    ((= tipologia "OPERACAO") (olimpo-operacao bbox dims orient))
    (T (princ (strcat "\n[OLIMPO] Tipologia desconhecida: " tipologia)))
  )
  (princ)
)

;;; ------------------------------------------------------------
;;; Helpers compartilhados
;;; ------------------------------------------------------------

;; Solicita a selecao de uma polyline fechada e retorna o vla-object
(defun olimpo-selecionar-polyline ( / ent obj tipo)
  (princ "\nSelecione a polyline fechada do ambiente: ")
  (setq ent (car (entsel)))
  (if ent
    (progn
      (setq obj  (vlax-ename->vla-object ent)
            tipo (vla-get-ObjectName obj))
      (if (member tipo '("AcDbPolyline" "AcDb2dPolyline"))
        obj
        (progn
          (princ (strcat "\n[OLIMPO] Objeto selecionado nao e polyline (" tipo ")."))
          nil
        )
      )
    )
    nil
  )
)

;; Retorna o bounding box no formato ( (xmin ymin zmin) (xmax ymax zmax) )
(defun olimpo-bbox (obj / minpt maxpt)
  (vla-GetBoundingBox obj 'minpt 'maxpt)
  (list (vlax-safearray->list minpt)
        (vlax-safearray->list maxpt))
)

;; Centro geometrico do bbox
(defun olimpo-bbox-centro (bbox)
  (list (/ (+ (car  (car bbox)) (car  (cadr bbox))) 2.0)
        (/ (+ (cadr (car bbox)) (cadr (cadr bbox))) 2.0)
        0.0)
)

;; Pergunta a orientacao da parede principal (FASE 1)
(defun olimpo-perguntar-orientacao ( / resp)
  (initget "N S L O")
  (setq resp (getkword "\nParede principal [N/S/L/O] <N>: "))
  (if resp resp "N")
)

;; Insere um bloco do arquivo de biblioteca em um ponto, com escala e rotacao
;; nome    -> string com o nome do bloco
;; pt      -> ponto de insercao (lista de 3)
;; escala  -> fator de escala uniforme (real)
;; rotacao -> rotacao em radianos (real)
(defun olimpo-inserir-bloco (nome pt escala rotacao / espaco bloco)
  (setq espaco
    (if (= 1 (getvar "CVPORT"))
      (vla-get-PaperSpace (vla-get-ActiveDocument (vlax-get-acad-object)))
      (vla-get-ModelSpace (vla-get-ActiveDocument (vlax-get-acad-object)))
    )
  )
  (setq bloco
    (vla-InsertBlock
      espaco
      (vlax-3d-point pt)
      nome
      escala escala escala
      rotacao
    )
  )
  bloco
)

(princ "\n[OLIMPO] Plugin carregado. Digite OLIMPO para iniciar.")
(princ)
