// Texto centrado, con color y escala
function ui_text(_x, _y, _str, _col, _scale) {
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(_col);
    draw_text_transformed(_x, _y, _str, _scale, _scale, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}

function ui_button_hit(_cx, _cy, _mx, _my) {
    var _w = sprite_get_width(spr_button);
    var _h = sprite_get_height(spr_button);
    return point_in_rectangle(_mx, _my, _cx - _w / 2, _cy - _h / 2, _cx + _w / 2, _cy + _h / 2);
}

// Botón centrado en (_cx, _cy)
function ui_button(_cx, _cy, _label, _selected) {
    var _w = sprite_get_width(spr_button);
    var _h = sprite_get_height(spr_button);
    var _tint = _selected ? c_white : make_colour_rgb(150, 140, 190);

    draw_sprite_ext(spr_button, 0,
        floor(_cx - _w / 2) + sprite_get_xoffset(spr_button),
        floor(_cy - _h / 2) + sprite_get_yoffset(spr_button),
        1, 1, 0, _tint, 1);

    ui_text(_cx, _cy, _label, _selected ? c_yellow : c_white, 1);
}

// Posición de los botones de un panel
function panel_btn_x(_i, _n) {
    if (_n == 2) return PANEL_X + PANEL_W / 2 + (_i == 0 ? -104 : 104);
    return PANEL_X + PANEL_W / 2;
}
function panel_btn_y(_i, _n) {
    if (_n == 2) return PANEL_Y + 250;
    return PANEL_Y + 134 + _i * 58;
}

// Qué panel hay: 0 = ninguno, 1 = victoria, 2 = derrota, 3 = pausa
function ui_panel_kind() {
    if (global.game_state == "paused") return 3;
    if (global.end_timer > 0) return 0;
    if (global.game_state == "won")  return 1;
    if (global.game_state == "lost") return 2;
    return 0;
}

function ui_panel_buttons(_kind) { return (_kind == 3) ? 3 : 2; }

function draw_panel(_kind, _sel) {
    draw_set_color(c_black);
    draw_set_alpha(0.6);
    draw_rectangle(0, 0, VIEW_W, VIEW_H, false);
    draw_set_alpha(1);
    draw_set_color(c_white);

    draw_sprite_stretched(spr_panel, 0, PANEL_X, PANEL_Y, PANEL_W, PANEL_H);

    var _cx = PANEL_X + PANEL_W / 2;
    var _labels;

    if (_kind == 3) {
        ui_text(_cx, PANEL_Y + 44, "PAUSA", c_aqua, 4);
        ui_text(_cx, PANEL_Y + 88, "NIVEL " + string(global.current_level)
                                 + "   ENEMIGOS " + string(instance_number(obj_enemy)) + "/" + string(global.enemy_total),
                c_white, 2);
        _labels = ["CONTINUAR", "REINTENTAR", "MENU"];
    } else if (_kind == 1) {
        ui_text(_cx, PANEL_Y + 70,  "VICTORIA", c_yellow, 4);
        ui_text(_cx, PANEL_Y + 140, "NIVEL " + string(global.current_level) + " COMPLETADO", c_white, 2);
        _labels = [(global.current_level < 3) ? "SIGUIENTE" : "REPETIR", "MENU"];
    } else {
        ui_text(_cx, PANEL_Y + 70,  "DERROTA", c_red, 4);
        ui_text(_cx, PANEL_Y + 140, "TE QUEDASTE SIN VIDA", c_white, 2);
        _labels = ["REINTENTAR", "MENU"];
    }

    var _n = array_length(_labels);
    for (var _i = 0; _i < _n; _i++) {
        ui_button(panel_btn_x(_i, _n), panel_btn_y(_i, _n), _labels[_i], _sel == _i);
    }
}

function panel_activate(_kind, _i) {
    if (_kind == 3) {
        switch (_i) {
            case 0: game_resume(); break;
            case 1: start_level(global.current_level); break;
            case 2: scr_menu("back"); break;
        }
    } else if (_kind == 1) {
        if (_i == 0) {
            if (global.current_level < 3) start_level(global.current_level + 1);
            else start_level(global.current_level);
        } else {
            scr_menu("back");
        }
    } else {
        if (_i == 0) start_level(global.current_level);
        else scr_menu("back");
    }
}