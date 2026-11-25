# OLIMPO - plugin AutoCAD (Fase 1)

## Instalação
1. Copie a pasta `OLIMPO` para `C:\OLIMPO\` (ou outro local).
2. No AutoCAD: `OPTIONS` > aba *Files* > *Support File Search Path* > adicione a pasta `OLIMPO`.
3. Também em `OPTIONS` > *Trusted Locations*, adicione a mesma pasta (evita aviso de segurança).
4. Carregue com `APPLOAD` > `OLIMPO.lsp` (ou adicione ao *Startup Suite*).
5. Digite `OLIMPO`.

## Configurações (topo do `OLIMPO.lsp`)
- `*OLIMPO-BIBLIOTECA*` – caminho do .dwg com os blocos
- `*OLIMPO-LAYER*` – layer onde os blocos são inseridos
- `*OLIMPO-FATOR*` – unidade do desenho (1 = m, 100 = cm, 1000 = mm)

## Como as regras funcionam
Cada arquivo em `layouts\` recebe as medidas do ambiente em metros, já "giradas"
para a parede de referência escolhida, e devolve uma lista de blocos com posição.
O `OLIMPO.lsp` cuida de converter para o desenho e inserir.
