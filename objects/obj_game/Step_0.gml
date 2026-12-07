if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());

if (room_is_level()) {
    // Pausa: Esc o P
    var _key = keyboard_check_pressed(vk_escape) or keyboard_check_pressed(ord("P"));
    if (_key) {
        if (global.game_state == "playing")     game_pause();
        else if (global.game_state == "paused") game_resume();
    }

    // Derrota o victoria
    if (global.game_state == "playing") {
        if (!instance_exists(obj_player)) {
            global.game_state = "lost";
            global.end_timer = 0.75 * room_speed;
        } else if (global.enemy_total > 0 and instance_number(obj_enemy) == 0) {
            global.game_state = "won";
            global.end_timer = 0.75 * room_speed;
        }
    }

    if (global.end_timer > 0) global.end_timer--;

    // Paneles
    var _kind = ui_panel_kind();
    if (_kind != end_prev) {
        end_sel   = 0;
        end_prev  = _kind;
        end_delay = PANEL_INPUT_FR;
    }
    if (end_delay > 0) end_delay--;

    if (_kind != 0) {
        var _n  = ui_panel_buttons(_kind);
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);

        var _hover = -1;
        for (var _i = 0; _i < _n; _i++) {
            if (ui_button_hit(panel_btn_x(_i, _n), panel_btn_y(_i, _n), _mx, _my)) _hover = _i;
        }

        // Teclado: arriba/izquierda = anterior, abajo/derecha = siguiente
        if (keyboard_check_pressed(vk_up) or keyboard_check_pressed(vk_left)
            or keyboard_check_pressed(ord("W")) or keyboard_check_pressed(ord("A"))) {
            end_sel = (end_sel - 1 + _n) mod _n;
        }
        if (keyboard_check_pressed(vk_down) or keyboard_check_pressed(vk_right)
            or keyboard_check_pressed(ord("S")) or keyboard_check_pressed(ord("D"))) {
            end_sel = (end_sel + 1) mod _n;
        }

        // Mouse: el hover solo selecciona si el mouse se movió
        if (_hover != -1 and (_mx != end_mx or _my != end_my)) end_sel = _hover;
        end_mx = _mx;
        end_my = _my;

        // Activar, con un breve retardo para evitar clics accidentales
        var _act = -1;
        if (end_delay <= 0) {
            if (keyboard_check_pressed(vk_enter) or keyboard_check_pressed(vk_space)) _act = end_sel;
            if (mouse_check_button_pressed(mb_left) and _hover != -1) _act = _hover;
        }
        if (_act != -1) panel_activate(_kind, _act);
    }
}