draw_self()

if (DEBUG){
	if (path_exists(path)) {
	    draw_path(path, x, y, true);
	}
	draw_circle_color(last_known_x, last_known_y, 8, c_yellow, c_yellow, false);
	draw_circle(x, y, follow_threshold, true)
	draw_circle_color(x, y, attack_threshold, c_red, c_red, true);
	var _c = inertia_done? c_orange : c_yellow;
	draw_circle_colour(last_known_x,last_known_y, 8, _c, _c, false);

	if(instance_exists(obj_player)){
		var _color = c_red
		if(is_in_view){
			_color = c_green
		}
		draw_line_color(x, y, obj_player.x, obj_player.y, _color, _color)
	}

	draw_set_halign(fa_center)
	draw_text_transformed(x, y - 100, state, 2, 2, 0)
	draw_text_transformed(x, y - 130, string(hp_), 2, 2, 0)
	draw_set_halign(fa_left)
}