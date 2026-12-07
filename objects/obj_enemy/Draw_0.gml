// se dibuja el sprite para que pueda rotar
draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, aim_dir, c_white, 1);

if (defending){
	draw_set_alpha(0.3);
	draw_circle_color(x, y, 36, c_aqua, c_aqua, false);
	draw_set_alpha(1);
	draw_circle_color(x, y, 36, c_aqua, c_aqua, true);
}

if (DEBUG) {
    if (path_exists(path)) draw_path(path, x, y, true);
    draw_circle(x, y, follow_threshold, true);
    draw_circle_color(x, y, attack_threshold, c_red, c_red, true);

    var _c = inertia_done ? c_orange : c_yellow;
    draw_circle_color(last_known_x, last_known_y, 8, _c, _c, false);

    if (instance_exists(obj_player)) {
        var _col = is_in_view ? c_green : c_red;
        draw_line_color(x, y, obj_player.x, obj_player.y, _col, _col);
    }

    draw_set_halign(fa_center);
    draw_text_transformed(x, y - 100, tipo + " / " + state, 2, 2, 0);
    draw_text_transformed(x, y - 130, string(hp_), 2, 2, 0);
    draw_set_halign(fa_left);
}

// barra de vida
var _bw = 40;
var _bx = x - _bw / 2;
var _by = y - 42;

var _ratio = clamp(hp_ / hp_max, 0, 1);
draw_bar(_bx, _by, _bw, 6, _ratio, merge_color(c_red, c_lime, _ratio), c_dkgray);

// Escudo: solo si se está usando o no está lleno
if (defending or shield_broken or shield < shield_max) {
    draw_bar(_bx, _by + 8, _bw, 4, shield / shield_max, shield_broken ? c_orange : c_aqua, c_dkgray);
}