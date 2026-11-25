# OLIMPO – Plano do plugin ZWCAD

Olimpo Real Estate · gerador de layouts corporativos para ZWCAD 2026 Professional

## Decisões tomadas

| Tema | Decisão |
|---|---|
| CAD | Só ZWCAD 2026 Professional |
| Linguagem | C# (.NET Framework 4.8 – a confirmar na Etapa 0) |
| Compilação | GitHub Actions compila o `.dll`; o usuário só baixa e carrega (`NETLOAD`) |
| Formato das salas | Qualquer polyline fechada (não só retângulos) |
| Porta | Obrigatória – define circulação e acesso |
| Resultado | Plugin gera várias arrumações e mostra as melhores para o usuário escolher |
| Primeira tipologia | Operação (baias) |
| Biblioteca de blocos | Já existe em um `.dwg` |
| LISPs atuais | INSERTML, MLTEXT, BCONTAGEM, MTDFIELD, COMPT continuam como estão |
| Esqueleto LISP (`OLIMPO/`) | Fica só como referência |

## Arquitetura

```
OlimpoMotor   (C# puro, sem ZWCAD – testável fora do CAD)
  ├─ Geometria: polígono da sala, porta, folgas das paredes, colisões
  ├─ Regras por tipologia (medidas, corredores, quantidades)
  ├─ Gerador: cria muitas arrumações candidatas
  └─ Avaliação: dá nota e devolve as melhores opções distintas

OlimpoZW      (plugin ZWCAD – .dll)
  ├─ Comando OLIMPO + painel lateral (tipologias e miniaturas das opções)
  ├─ Leitura da polyline e da porta no desenho
  ├─ Preview das opções na sala + ajuste manual
  ├─ Importação dos blocos da biblioteca .dwg
  └─ Botões para os LISPs existentes
```

Biblioteca de geometria sugerida: **Clipper2** (código aberto, faz recuo de paredes e
interseção de polígonos).

## Etapas

| # | Entrega | Validação |
|---|---|---|
| 0 | Comando `OLIMPO` que escreve "olá" no ZWCAD, compilado pelo GitHub | Usuário carrega no ZWCAD |
| 1 | Motor da Operação: gera opções e imagens (PNG/SVG) para aprovar as regras | Usuário aprova as imagens |
| 2 | Inserção real: seleciona sala + porta, escolhe a opção e insere os blocos | Usuário testa no ZWCAD |
| 3 | Painel visual com miniaturas + preview na sala + ajuste manual | Usuário testa no ZWCAD |
| 4 | Copa, Banheiro, Reunião, Espera + instalador para a empresa | Usuário + equipe |

## Em aberto

- Como a porta aparece no desenho (bloco? qual nome?)
- Regras da Operação: módulos de baia, corredores, afastamentos
- Nomes e pontos de inserção dos blocos da Operação
- Critérios de "melhor arrumação" e o peso de cada um
