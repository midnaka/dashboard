;;; ==========================================================================
;;; layouts/OPERACAO.lsp - Regra parametrica da tipologia OPERACAO
;;; Parte do plugin OLIMPO (carregado automaticamente pelo OLIMPO.lsp)
;;; ==========================================================================
;;
;; ENTRADA: "dados" = lista com as medidas do ambiente (em METROS):
;;   (OLIMPO:dado "COMPRIMENTO"  dados) -> comprimento da parede de referencia
;;   (OLIMPO:dado "PROFUNDIDADE" dados) -> medida perpendicular a ela
;;   (OLIMPO:dado "AREA"         dados) -> area real da polyline (m2)
;;   (OLIMPO:dado "ORIENTACAO"   dados) -> "Norte" / "Sul" / "Leste" / "Oeste"
;;
;; SAIDA: lista de elementos no formato
;;   ("NOME_DO_BLOCO" (x y) rotacao escala)
;; com (x y) no sistema LOCAL: X ao longo da parede de referencia,
;; Y entrando no ambiente, origem no canto esquerdo da parede.
;; ==========================================================================

(vl-load-com)

(defun OLIMPO:LAYOUT-OPERACAO (dados / comp prof area elementos)
  (setq comp (OLIMPO:dado "COMPRIMENTO"  dados)
        prof (OLIMPO:dado "PROFUNDIDADE" dados)
        area (OLIMPO:dado "AREA"         dados)
  )
  (OLIMPO:msg (strcat "OPERACAO: parede de referencia " (OLIMPO:num comp)
                      " m, profundidade " (OLIMPO:num prof) " m"))

  ;; ------------------------------------------------------------------------
  ;; PENDENTE: regras parametricas da OPERACAO (aguardando definicao).
  ;;
  ;; Por enquanto devolve 2 elementos de TESTE para validar a orientacao:
  ;;   - um no meio da parede de referencia
  ;;   - um no centro do ambiente
  ;; Como os blocos "TESTE_..." nao existem, o plugin desenha marcadores.
  ;; ------------------------------------------------------------------------
  (setq elementos
    (list
      (list "TESTE_PAREDE" (list (/ comp 2.0) 0.0)          0.0 1.0)
      (list "TESTE_CENTRO" (list (/ comp 2.0) (/ prof 2.0)) 0.0 1.0)
    )
  )
  elementos
)

(princ)
