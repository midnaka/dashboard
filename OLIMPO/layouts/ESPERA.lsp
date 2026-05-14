;;; ============================================================
;;; layouts/ESPERA.lsp - Layout parametrico da tipologia ESPERA
;;; ============================================================
;;;
;;; Argumentos recebidos do despachante (OLIMPO.lsp):
;;;   bbox   -> ( (xmin ymin zmin) (xmax ymax zmax) )
;;;   dims   -> ( largura profundidade )
;;;   orient -> "N" | "S" | "L" | "O"
;;;
;;; TODO (aguardando definicao do usuario):
;;;   - Nomes dos blocos (sofa, poltrona, mesa de centro, balcao de recepcao?)
;;;   - Sofa sempre na parede principal?
;;;   - Poltronas em L ou enfileiradas?
;;;   - Mesa de centro proporcional ao sofa?
;;;   - Ponto de insercao de cada bloco
;;; ============================================================

(defun olimpo-espera (bbox dims orient / largura profundidade centro)
  (setq largura      (car  dims)
        profundidade (cadr dims)
        centro       (olimpo-bbox-centro bbox))

  (princ "\n[ESPERA] Tipologia ainda nao implementada.")
  (princ (strcat "\n  Largura:      " (rtos largura      2 2)))
  (princ (strcat "\n  Profundidade: " (rtos profundidade 2 2)))
  (princ (strcat "\n  Orientacao:   " orient))

  ;; TODO: aplicar regras parametricas e inserir blocos via olimpo-inserir-bloco
  (princ)
)
