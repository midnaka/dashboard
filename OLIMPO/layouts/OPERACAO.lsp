;;; ============================================================
;;; layouts/OPERACAO.lsp - Layout parametrico da tipologia OPERACAO
;;; ============================================================
;;;
;;; Argumentos recebidos do despachante (OLIMPO.lsp):
;;;   bbox   -> ( (xmin ymin zmin) (xmax ymax zmax) )
;;;   dims   -> ( largura profundidade )
;;;   orient -> "N" | "S" | "L" | "O"
;;;
;;; TODO (aguardando definicao do usuario):
;;;   - Nomes dos blocos (baia individual, cadeira, gaveteiro, divisoria?)
;;;   - Modulo de baia padrao (LxP) -> N de baias = floor(area / modulo)?
;;;   - Layout em fileiras paralelas? bancadas duplas (back-to-back)?
;;;   - Corredor de circulacao minima entre fileiras
;;;   - Ponto de insercao de cada bloco
;;; ============================================================

(defun olimpo-operacao (bbox dims orient / largura profundidade centro)
  (setq largura      (car  dims)
        profundidade (cadr dims)
        centro       (olimpo-bbox-centro bbox))

  (princ "\n[OPERACAO] Tipologia ainda nao implementada.")
  (princ (strcat "\n  Largura:      " (rtos largura      2 2)))
  (princ (strcat "\n  Profundidade: " (rtos profundidade 2 2)))
  (princ (strcat "\n  Orientacao:   " orient))

  ;; TODO: aplicar regras parametricas e inserir blocos via olimpo-inserir-bloco
  (princ)
)
