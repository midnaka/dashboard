;;; ============================================================
;;; layouts/REUNIAO.lsp - Layout parametrico da tipologia REUNIAO
;;; ============================================================
;;;
;;; Argumentos recebidos do despachante (OLIMPO.lsp):
;;;   bbox   -> ( (xmin ymin zmin) (xmax ymax zmax) )
;;;   dims   -> ( largura profundidade )
;;;   orient -> "N" | "S" | "L" | "O"
;;;
;;; TODO (aguardando definicao do usuario):
;;;   - Nomes dos blocos (mesa, cadeira, TV/tela, rack?)
;;;   - Mesa orientada ao maior eixo do ambiente?
;;;   - N de cadeiras em funcao do perimetro/comprimento da mesa?
;;;   - TV na parede menor / oposta a porta?
;;;   - Ponto de insercao de cada bloco
;;; ============================================================

(defun olimpo-reuniao (bbox dims orient / largura profundidade centro)
  (setq largura      (car  dims)
        profundidade (cadr dims)
        centro       (olimpo-bbox-centro bbox))

  (princ "\n[REUNIAO] Tipologia ainda nao implementada.")
  (princ (strcat "\n  Largura:      " (rtos largura      2 2)))
  (princ (strcat "\n  Profundidade: " (rtos profundidade 2 2)))
  (princ (strcat "\n  Orientacao:   " orient))

  ;; TODO: aplicar regras parametricas e inserir blocos via olimpo-inserir-bloco
  (princ)
)
