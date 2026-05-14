;;; ============================================================
;;; layouts/BANHEIRO.lsp - Layout parametrico da tipologia BANHEIRO
;;; ============================================================
;;;
;;; Argumentos recebidos do despachante (OLIMPO.lsp):
;;;   bbox   -> ( (xmin ymin zmin) (xmax ymax zmax) )
;;;   dims   -> ( largura profundidade )
;;;   orient -> "N" | "S" | "L" | "O"
;;;
;;; TODO (aguardando definicao do usuario):
;;;   - Nomes dos blocos (vaso, pia, box, mictorio, divisorias?)
;;;   - Regras: N de boxes por largura? distancia minima entre vasos?
;;;   - Pia / vaso sempre encostados na parede principal?
;;;   - Ponto de insercao de cada bloco
;;; ============================================================

(defun olimpo-banheiro (bbox dims orient / largura profundidade centro)
  (setq largura      (car  dims)
        profundidade (cadr dims)
        centro       (olimpo-bbox-centro bbox))

  (princ "\n[BANHEIRO] Tipologia ainda nao implementada.")
  (princ (strcat "\n  Largura:      " (rtos largura      2 2)))
  (princ (strcat "\n  Profundidade: " (rtos profundidade 2 2)))
  (princ (strcat "\n  Orientacao:   " orient))

  ;; TODO: aplicar regras parametricas e inserir blocos via olimpo-inserir-bloco
  (princ)
)
