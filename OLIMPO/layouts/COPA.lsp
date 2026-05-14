;;; ============================================================
;;; layouts/COPA.lsp - Layout parametrico da tipologia COPA
;;; ============================================================
;;;
;;; Argumentos recebidos do despachante (OLIMPO.lsp):
;;;   bbox   -> ( (xmin ymin zmin) (xmax ymax zmax) )
;;;   dims   -> ( largura profundidade )            ; em unidades do desenho
;;;   orient -> "N" | "S" | "L" | "O"               ; parede principal
;;;
;;; TODO (aguardando definicao do usuario):
;;;   - Nomes dos blocos de Copa na biblioteca .dwg
;;;   - Regra paramétrica: pia na parede menor? mesa centralizada?
;;;   - N de cadeiras em funcao da area / largura?
;;;   - Ponto de insercao de cada bloco (centro / canto / face)
;;; ============================================================

(defun olimpo-copa (bbox dims orient / largura profundidade centro)
  (setq largura      (car  dims)
        profundidade (cadr dims)
        centro       (olimpo-bbox-centro bbox))

  (princ "\n[COPA] Tipologia ainda nao implementada.")
  (princ (strcat "\n  Largura:      " (rtos largura      2 2)))
  (princ (strcat "\n  Profundidade: " (rtos profundidade 2 2)))
  (princ (strcat "\n  Orientacao:   " orient))

  ;; TODO: aplicar regras parametricas e inserir blocos via olimpo-inserir-bloco
  (princ)
)
