// ==========================================================================
// OLIMPO.dcl - Janela principal do plugin OLIMPO
// Olimpo Real Estate
//
// Cada tipologia tem:
//   img_xxx -> imagem clicavel (preview do slide previews\XXX.sld)
//   btn_xxx -> botao com o nome
// As chaves (key) precisam bater com *OLIMPO-TIPOLOGIAS* no OLIMPO.lsp.
// Textos sem acento de proposito (evita caracteres quebrados).
// ==========================================================================

// Modelo da imagem de preview (todas iguais)
olimpo_preview : image_button {
  width        = 20;
  height       = 10;
  aspect_ratio = 0;
  color        = -15;
  fixed_width  = true;
  fixed_height = true;
  alignment    = centered;
}

// Modelo do botao (todos iguais)
olimpo_botao : button {
  width       = 20;
  fixed_width = true;
  alignment   = centered;
}

olimpo_principal : dialog {
  label = "OLIMPO - Layouts Parametricos";

  : text {
    label = "Escolha a tipologia do ambiente:";
  }

  : row {
    : boxed_column {
      label = "Copa";
      : olimpo_preview { key = "img_copa"; }
      : olimpo_botao   { key = "btn_copa";     label = "&Copa"; }
    }
    : boxed_column {
      label = "Banheiro";
      : olimpo_preview { key = "img_banheiro"; }
      : olimpo_botao   { key = "btn_banheiro"; label = "&Banheiro"; }
    }
    : boxed_column {
      label = "Reuniao";
      : olimpo_preview { key = "img_reuniao"; }
      : olimpo_botao   { key = "btn_reuniao";  label = "&Reuniao"; }
    }
    : boxed_column {
      label = "Espera";
      : olimpo_preview { key = "img_espera"; }
      : olimpo_botao   { key = "btn_espera";   label = "&Espera"; }
    }
    : boxed_column {
      label = "Operacao";
      : olimpo_preview { key = "img_operacao"; }
      : olimpo_botao   { key = "btn_operacao"; label = "&Operacao"; }
    }
  }

  spacer;

  : row {
    : text {
      key   = "versao";
      label = "";
      width = 30;
    }
    cancel_button;
  }
}
