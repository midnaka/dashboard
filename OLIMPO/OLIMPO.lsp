;;; ==========================================================================
;;; OLIMPO.lsp
;;; Plugin de layouts parametricos - Olimpo Real Estate (Sao Paulo)
;;;
;;; Comando principal: OLIMPO
;;;
;;; FASE 1 (este arquivo):
;;;   1. Janela DCL com as 5 tipologias
;;;   2. Usuario seleciona a polyline fechada do ambiente
;;;   3. Calcula dimensoes pelo bounding box
;;;   4. Pergunta a parede de referencia (Norte/Sul/Leste/Oeste)
;;;   5. Chama a regra da tipologia e insere os blocos
;;;
;;; FASE 2 (futuro): preview com grread sobre a mesma lista de elementos.
;;;
;;; OBS: as mensagens para o usuario estao SEM acento de proposito, para
;;;      evitar caracteres quebrados na command line / DCL.
;;; ==========================================================================

(vl-load-com)

;;; --------------------------------------------------------------------------
;;; CONFIGURACAO GERAL  (valores que voce pode editar)
;;; --------------------------------------------------------------------------

(setq *OLIMPO-VERSAO* "0.1 - Fase 1")

;; Pasta onde o plugin esta instalado.
;; Tentamos descobrir sozinhos (funciona se a pasta OLIMPO estiver no
;; "Support File Search Path" do AutoCAD). Se nao achar, usa o caminho padrao.
(setq *OLIMPO-DIR-PADRAO* "C:\\OLIMPO\\")   ; <-- AJUSTAR se necessario

(setq *OLIMPO-DIR*
  (if (findfile "OLIMPO.lsp")
    (strcat (vl-filename-directory (findfile "OLIMPO.lsp")) "\\")
    *OLIMPO-DIR-PADRAO*
  )
)

;; Arquivo .dwg com TODOS os blocos da biblioteca
(setq *OLIMPO-BIBLIOTECA* (strcat *OLIMPO-DIR* "OLIMPO_BLOCOS.dwg")) ; <-- A DEFINIR

;; Layer onde os blocos do layout sao inseridos
(setq *OLIMPO-LAYER* "OLIMPO-LAYOUT")                                 ; <-- A DEFINIR

;; Fator de unidade: as regras das tipologias sao escritas em METROS.
;; Este fator converte metros -> unidade do desenho.
;;   desenho em metros      -> 1.0
;;   desenho em centimetros -> 100.0
;;   desenho em milimetros  -> 1000.0
(setq *OLIMPO-FATOR* 100.0)                                           ; <-- A CONFIRMAR

;; Lista das tipologias: (CHAVE  "Texto do botao")
;; A CHAVE e usada para achar o arquivo layouts\CHAVE.lsp
;; e a funcao OLIMPO:LAYOUT-CHAVE.
(setq *OLIMPO-TIPOLOGIAS*
  '(("COPA"     "Copa")
    ("BANHEIRO" "Banheiro")
    ("REUNIAO"  "Reuniao")
    ("ESPERA"   "Espera")
    ("OPERACAO" "Operacao")
   )
)

;; Guarda o arquivo de biblioteca aberto (ObjectDBX) durante o comando
(setq *OLIMPO-DBX* nil)


;;; --------------------------------------------------------------------------
;;; FUNCOES AUXILIARES (usadas por todos os modulos)
;;; --------------------------------------------------------------------------

;; Mensagem padrao na command line
(defun OLIMPO:msg (txt)
  (princ (strcat "\nOLIMPO >> " txt))
  (princ)
)

;; Formata numero com 2 casas decimais
(defun OLIMPO:num (valor)
  (rtos valor 2 2)
)

;; Le um valor da lista de dados do ambiente. Ex: (OLIMPO:dado "AREA" dados)
(defun OLIMPO:dado (chave dados)
  (cdr (assoc chave dados))
)

;; Converte um ponto do sistema LOCAL (em metros) para o desenho (mundo).
;;
;; Sistema local = "olhando para a parede de referencia":
;;   - X local corre AO LONGO da parede de referencia
;;   - Y local entra para DENTRO do ambiente (Y = 0 e a propria parede)
;;   - origem (0,0) = canto esquerdo da parede de referencia
;;
;; Assim cada tipologia escreve as regras sempre do mesmo jeito,
;; sem se preocupar com Norte/Sul/Leste/Oeste.
(defun OLIMPO:local->mundo (pt sis / origem ang x y)
  (setq origem (car sis)
        ang    (cadr sis)
        x      (* (car pt)  *OLIMPO-FATOR*)
        y      (* (cadr pt) *OLIMPO-FATOR*)
  )
  (list (+ (car origem)  (- (* x (cos ang)) (* y (sin ang))))
        (+ (cadr origem) (+ (* x (sin ang)) (* y (cos ang))))
        0.0
  )
)


;;; --------------------------------------------------------------------------
;;; CARREGAMENTO DOS MODULOS (layouts\ e lib\)
;;; --------------------------------------------------------------------------

(defun OLIMPO:carregar-modulos ( / arquivos caminho ok falhas)
  (setq arquivos
    (append
      (mapcar '(lambda (t1) (strcat "layouts\\" (car t1) ".lsp")) *OLIMPO-TIPOLOGIAS*)
      '("lib\\INSERTML.lsp" "lib\\MLTEXT.lsp")
    )
    ok 0 falhas 0
  )
  (foreach arq arquivos
    (setq caminho (strcat *OLIMPO-DIR* arq))
    (if (findfile caminho)
      (if (vl-catch-all-error-p (vl-catch-all-apply 'load (list caminho)))
        (progn (OLIMPO:msg (strcat "Erro ao carregar: " arq)) (setq falhas (1+ falhas)))
        (setq ok (1+ ok))
      )
      (progn (OLIMPO:msg (strcat "Arquivo nao encontrado: " arq)) (setq falhas (1+ falhas)))
    )
  )
  (OLIMPO:msg (strcat (itoa ok) " modulo(s) carregado(s), " (itoa falhas) " com problema."))
)


;;; --------------------------------------------------------------------------
;;; JANELA DCL
;;; --------------------------------------------------------------------------

;; Desenha o preview estatico de cada tipologia.
;; Procura um slide em previews\CHAVE.sld (criado com o comando MSLIDE).
;; Se nao existir, desenha so um retangulo cinza como "placeholder".
(defun OLIMPO:preencher-preview (chave / tile sld w h)
  (setq tile (strcat "img_" (strcase chave t))
        sld  (strcat *OLIMPO-DIR* "previews\\" chave ".sld")
        w    (dimx_tile tile)
        h    (dimy_tile tile)
  )
  (start_image tile)
  (fill_image 0 0 w h -15)                     ; fundo = cor da janela
  (if (findfile sld)
    (slide_image 0 0 w h sld)
    (progn                                     ; placeholder: retangulo
      (vector_image 3 3 (- w 4) 3 8)
      (vector_image (- w 4) 3 (- w 4) (- h 4) 8)
      (vector_image (- w 4) (- h 4) 3 (- h 4) 8)
      (vector_image 3 (- h 4) 3 3 8)
    )
  )
  (end_image)
)

;; Abre a janela e devolve a CHAVE escolhida ("COPA", ...) ou nil se cancelar.
(defun OLIMPO:abrir-janela ( / dcl id resp n chave)
  (setq dcl (strcat *OLIMPO-DIR* "OLIMPO.dcl"))
  (cond
    ((not (findfile dcl))
     (OLIMPO:msg (strcat "Arquivo DCL nao encontrado: " dcl))
     nil
    )
    ((< (setq id (load_dialog dcl)) 0)
     (OLIMPO:msg "Nao foi possivel carregar o DCL.")
     nil
    )
    ((not (new_dialog "olimpo_principal" id))
     (unload_dialog id)
     (OLIMPO:msg "Janela 'olimpo_principal' nao encontrada no DCL.")
     nil
    )
    (t
     (set_tile "versao" (strcat "Versao " *OLIMPO-VERSAO*))
     ;; Cada tipologia recebe um codigo de retorno: 2, 3, 4, 5, 6
     ;; (0 e 1 sao reservados pelo AutoCAD para Cancelar / OK)
     (setq n 2)
     (foreach t1 *OLIMPO-TIPOLOGIAS*
       (setq chave (strcase (car t1) t))
       (OLIMPO:preencher-preview (car t1))
       (action_tile (strcat "btn_" chave) (strcat "(done_dialog " (itoa n) ")"))
       (action_tile (strcat "img_" chave) (strcat "(done_dialog " (itoa n) ")"))
       (setq n (1+ n))
     )
     (action_tile "cancel" "(done_dialog 0)")
     (setq resp (start_dialog))
     (unload_dialog id)
     (if (>= resp 2)
       (car (nth (- resp 2) *OLIMPO-TIPOLOGIAS*))
       nil
     )
    )
  )
)


;;; --------------------------------------------------------------------------
;;; SELECAO E LEITURA DO AMBIENTE
;;; --------------------------------------------------------------------------

;; Pede a polyline fechada. Repete se o usuario errar o clique.
;; Retorna o ename ou nil (se apertar Enter/Esc).
(defun OLIMPO:selecionar-ambiente ( / sel ent dxf fim)
  (while (not fim)
    (setvar "ERRNO" 0)
    (setq sel (entsel "\nOLIMPO >> Selecione a polyline FECHADA do ambiente: "))
    (cond
      ((and (null sel) (= (getvar "ERRNO") 7))      ; clicou no vazio
       (OLIMPO:msg "Nada selecionado, tente de novo.")
      )
      ((null sel)                                   ; Enter = desistiu
       (setq fim t ent nil)
      )
      (t
       (setq dxf (entget (car sel)))
       (cond
         ((/= (cdr (assoc 0 dxf)) "LWPOLYLINE")
          (OLIMPO:msg "O objeto nao e uma polyline.")
         )
         ((/= 1 (logand 1 (cdr (assoc 70 dxf))))
          (OLIMPO:msg "A polyline nao esta fechada (use PEDIT > Close).")
         )
         (t (setq fim t ent (car sel)))
       )
      )
    )
  )
  ent
)

;; Le as dimensoes da polyline pelo bounding box.
;; Retorna uma lista de dados (valores de medida ja em METROS).
(defun OLIMPO:ler-ambiente (ent / obj pmin pmax p1 p2)
  (setq obj (vlax-ename->vla-object ent))
  (vla-getboundingbox obj 'pmin 'pmax)
  (setq p1 (vlax-safearray->list pmin)
        p2 (vlax-safearray->list pmax)
  )
  (list
    (cons "MIN"     p1)                                          ; canto inf. esq. (unid. desenho)
    (cons "MAX"     p2)                                          ; canto sup. dir. (unid. desenho)
    (cons "LARG_X"  (/ (- (car p2)  (car p1))  *OLIMPO-FATOR*))  ; medida em X (m)
    (cons "ALT_Y"   (/ (- (cadr p2) (cadr p1)) *OLIMPO-FATOR*))  ; medida em Y (m)
    (cons "AREA"    (/ (vla-get-area obj) (* *OLIMPO-FATOR* *OLIMPO-FATOR*))) ; area real (m2)
    (cons "LAYER"   (vla-get-layer obj))
  )
)

;; Pergunta a parede de referencia.
;; Norte = parede de CIMA na tela, Sul = BAIXO, Leste = DIREITA, Oeste = ESQUERDA.
(defun OLIMPO:pedir-orientacao ( / r)
  (initget "Norte Sul Leste Oeste")
  (setq r (getkword "\nOLIMPO >> Parede de referencia [Norte/Sul/Leste/Oeste] <Sul>: "))
  (if r r "Sul")
)

;; Monta o "sistema local" a partir da orientacao escolhida.
;; Retorna: (origem angulo comprimento-da-parede profundidade)
;;   origem/angulo em unidades do desenho; comprimento/profundidade em metros.
(defun OLIMPO:sistema-local (dados orient / p1 p2 x1 y1 x2 y2 lx ly)
  (setq p1 (OLIMPO:dado "MIN" dados)  p2 (OLIMPO:dado "MAX" dados)
        x1 (car p1) y1 (cadr p1)      x2 (car p2) y2 (cadr p2)
        lx (OLIMPO:dado "LARG_X" dados)
        ly (OLIMPO:dado "ALT_Y" dados)
  )
  (cond
    ((= orient "Sul")   (list (list x1 y1) 0.0          lx ly)) ; parede de baixo
    ((= orient "Norte") (list (list x2 y2) pi           lx ly)) ; parede de cima
    ((= orient "Oeste") (list (list x1 y2) (* 1.5 pi)   ly lx)) ; parede da esquerda
    ((= orient "Leste") (list (list x2 y1) (* 0.5 pi)   ly lx)) ; parede da direita
  )
)


;;; --------------------------------------------------------------------------
;;; BIBLIOTECA DE BLOCOS (importacao via ObjectDBX, sem abrir o arquivo na tela)
;;; --------------------------------------------------------------------------

;; Abre o .dwg da biblioteca "por tras" (uma vez por comando)
(defun OLIMPO:abrir-biblioteca ( / dbx res)
  (cond
    (*OLIMPO-DBX*)
    ((not (findfile *OLIMPO-BIBLIOTECA*))
     (OLIMPO:msg (strcat "Biblioteca nao encontrada: " *OLIMPO-BIBLIOTECA*))
     nil
    )
    (t
     (setq dbx (vla-getinterfaceobject (vlax-get-acad-object)
                 (strcat "ObjectDBX.AxDbDocument." (itoa (atoi (getvar "ACADVER"))))))
     (setq res (vl-catch-all-apply 'vla-open (list dbx *OLIMPO-BIBLIOTECA*)))
     (if (vl-catch-all-error-p res)
       (progn
         (vlax-release-object dbx)
         (OLIMPO:msg "Nao foi possivel abrir a biblioteca de blocos.")
         nil
       )
       (setq *OLIMPO-DBX* dbx)
     )
    )
  )
)

;; Fecha a biblioteca (chamado no fim do comando e em caso de erro)
(defun OLIMPO:fechar-biblioteca ()
  (if *OLIMPO-DBX*
    (progn
      (vl-catch-all-apply 'vlax-release-object (list *OLIMPO-DBX*))
      (setq *OLIMPO-DBX* nil)
    )
  )
)

;; Garante que o bloco existe no desenho atual; se nao, copia da biblioteca.
(defun OLIMPO:garantir-bloco (nome / dbx blk arr res)
  (cond
    ((tblsearch "BLOCK" nome) t)
    ((setq dbx (OLIMPO:abrir-biblioteca))
     (setq blk (vl-catch-all-apply 'vla-item (list (vla-get-blocks dbx) nome)))
     (if (vl-catch-all-error-p blk)
       nil
       (progn
         (setq arr (vlax-make-safearray vlax-vbobject '(0 . 0)))
         (vlax-safearray-fill arr (list blk))
         (setq res (vl-catch-all-apply 'vla-copyobjects
                     (list dbx arr
                           (vla-get-blocks (vla-get-activedocument (vlax-get-acad-object))))))
         (and (not (vl-catch-all-error-p res)) (tblsearch "BLOCK" nome))
       )
     )
    )
    (t nil)
  )
)


;;; --------------------------------------------------------------------------
;;; CALCULO E INSERCAO DOS ELEMENTOS
;;; --------------------------------------------------------------------------
;;
;; Cada tipologia (layouts\XXX.lsp) devolve uma LISTA DE ELEMENTOS.
;; Cada elemento tem o formato:
;;
;;   ("NOME_DO_BLOCO"  (x y)  rotacao  escala)
;;
;;   (x y)   -> posicao no sistema LOCAL, em metros
;;   rotacao -> em radianos, relativa a parede de referencia
;;   escala  -> fator de escala do bloco (1.0 = tamanho original)
;;
;; Essa separacao (calcular x inserir) e o que vai permitir, na Fase 2,
;; desenhar o preview com grread usando exatamente a mesma lista.

;; Chama a funcao OLIMPO:LAYOUT-<TIPOLOGIA>
(defun OLIMPO:calcular-layout (tipologia dados / fn)
  (setq fn (eval (read (strcat "OLIMPO:LAYOUT-" tipologia))))
  (if fn
    (apply fn (list dados))
    (progn
      (OLIMPO:msg (strcat "Regra da tipologia " tipologia " nao carregada."))
      nil
    )
  )
)

;; Cria o layer do plugin se ainda nao existir
(defun OLIMPO:garantir-layer (doc)
  (if (not (tblsearch "LAYER" *OLIMPO-LAYER*))
    (vla-add (vla-get-layers doc) *OLIMPO-LAYER*)
  )
)

;; Desenha um marcador (circulo + nome) quando o bloco nao existe.
;; Serve para testar posicoes antes da biblioteca estar pronta.
(defun OLIMPO:marcador (ms pt nome / c tx)
  (setq c  (vla-addcircle ms (vlax-3d-point pt) (* 0.15 *OLIMPO-FATOR*))
        tx (vla-addtext ms nome (vlax-3d-point pt) (* 0.10 *OLIMPO-FATOR*))
  )
  (vla-put-layer c  *OLIMPO-LAYER*)
  (vla-put-layer tx *OLIMPO-LAYER*)
)

;; Insere todos os elementos. Retorna quantos blocos foram inseridos.
(defun OLIMPO:inserir-elementos (doc elementos sis / ms nome pt rot esc obj n)
  (setq ms (vla-get-modelspace doc)
        n  0
  )
  (OLIMPO:garantir-layer doc)
  (foreach el elementos
    (setq nome (nth 0 el)
          pt   (OLIMPO:local->mundo (nth 1 el) sis)
          rot  (+ (cadr sis) (nth 2 el))
          esc  (nth 3 el)
    )
    (if (OLIMPO:garantir-bloco nome)
      (progn
        (setq obj (vla-insertblock ms (vlax-3d-point pt) nome esc esc esc rot))
        (vla-put-layer obj *OLIMPO-LAYER*)
        (setq n (1+ n))
      )
      (progn
        (OLIMPO:msg (strcat "Bloco '" nome "' nao encontrado - marcador desenhado."))
        (OLIMPO:marcador ms pt nome)
      )
    )
  )
  n
)


;;; --------------------------------------------------------------------------
;;; COMANDO PRINCIPAL
;;; --------------------------------------------------------------------------

(defun C:OLIMPO ( / *error* doc tipologia ent dados orient sis elementos qtd)

  ;; Tratamento de erro: fecha a biblioteca e o undo mesmo se der problema
  (defun *error* (msg)
    (OLIMPO:fechar-biblioteca)
    (if doc (vla-endundomark doc))
    (if (not (wcmatch (strcase msg) "*BREAK*,*CANCEL*,*EXIT*"))
      (OLIMPO:msg (strcat "Erro: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-activedocument (vlax-get-acad-object)))
  (vla-startundomark doc)            ; tudo vira UM unico "desfazer" (U)

  (OLIMPO:msg (strcat "Olimpo Real Estate - versao " *OLIMPO-VERSAO*))

  ;; 1. Janela
  (setq tipologia (OLIMPO:abrir-janela))

  (cond
    ((null tipologia)
     (OLIMPO:msg "Comando cancelado.")
    )
    ;; 2. Polyline do ambiente
    ((null (setq ent (OLIMPO:selecionar-ambiente)))
     (OLIMPO:msg "Nenhum ambiente selecionado.")
    )
    (t
     ;; 3. Dimensoes
     (setq dados (OLIMPO:ler-ambiente ent))
     (OLIMPO:msg (strcat "Tipologia: " tipologia
                         " | " (OLIMPO:num (OLIMPO:dado "LARG_X" dados))
                         " x " (OLIMPO:num (OLIMPO:dado "ALT_Y" dados)) " m"
                         " | Area: " (OLIMPO:num (OLIMPO:dado "AREA" dados)) " m2"))

     ;; 4. Orientacao
     (setq orient (OLIMPO:pedir-orientacao)
           sis    (OLIMPO:sistema-local dados orient)
           dados  (append dados
                          (list (cons "ORIENTACAO"   orient)
                                (cons "COMPRIMENTO"  (nth 2 sis))   ; parede de referencia (m)
                                (cons "PROFUNDIDADE" (nth 3 sis))   ; perpendicular a ela (m)
                          ))
     )

     ;; 5. Regra da tipologia + insercao
     (setq elementos (OLIMPO:calcular-layout tipologia dados))
     (if elementos
       (progn
         (setq qtd (OLIMPO:inserir-elementos doc elementos sis))
         (OLIMPO:msg (strcat (itoa qtd) " de " (itoa (length elementos))
                             " elemento(s) inserido(s)."))
       )
       (OLIMPO:msg "Nenhum elemento calculado para este ambiente.")
     )
    )
  )

  (OLIMPO:fechar-biblioteca)
  (vla-endundomark doc)
  (princ)
)


;;; --------------------------------------------------------------------------
;;; INICIALIZACAO
;;; --------------------------------------------------------------------------
(OLIMPO:carregar-modulos)
(OLIMPO:msg (strcat "Plugin carregado de " *OLIMPO-DIR* " - digite OLIMPO para iniciar."))
(princ)
