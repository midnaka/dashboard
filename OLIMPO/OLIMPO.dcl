// ============================================================
// OLIMPO.dcl - Janela principal do plugin OLIMPO
// Olimpo Real Estate - Sao Paulo
// ============================================================

olimpo_main : dialog {
    label = "OLIMPO - Layouts Parametricos";
    initial_focus = "btn_copa";

    : text {
        label = "Selecione a tipologia do ambiente:";
        alignment = centered;
    }

    spacer_1;

    : row {
        // ---- Copa ----
        : column {
            : image_button {
                key    = "btn_copa";
                width  = 16;
                height = 8;
                color  = 1;
                fixed_width  = true;
                fixed_height = true;
            }
            : text { label = "Copa"; alignment = centered; }
        }
        // ---- Banheiro ----
        : column {
            : image_button {
                key    = "btn_banheiro";
                width  = 16;
                height = 8;
                color  = 2;
                fixed_width  = true;
                fixed_height = true;
            }
            : text { label = "Banheiro"; alignment = centered; }
        }
        // ---- Reuniao ----
        : column {
            : image_button {
                key    = "btn_reuniao";
                width  = 16;
                height = 8;
                color  = 3;
                fixed_width  = true;
                fixed_height = true;
            }
            : text { label = "Reuniao"; alignment = centered; }
        }
        // ---- Espera ----
        : column {
            : image_button {
                key    = "btn_espera";
                width  = 16;
                height = 8;
                color  = 4;
                fixed_width  = true;
                fixed_height = true;
            }
            : text { label = "Espera"; alignment = centered; }
        }
        // ---- Operacao ----
        : column {
            : image_button {
                key    = "btn_operacao";
                width  = 16;
                height = 8;
                color  = 5;
                fixed_width  = true;
                fixed_height = true;
            }
            : text { label = "Operacao"; alignment = centered; }
        }
    }

    spacer_1;

    : row {
        fixed_width = true;
        alignment   = centered;
        cancel_button;
    }
}
