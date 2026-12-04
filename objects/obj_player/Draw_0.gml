// parpadeo
var _alpha = 1;
if (blink_timer > 0 and ((blink_timer div 4) mod 2 == 0)) _alpha = 0.3;
draw_sprite_ext(sprite_index, image_index, x, y,1,1, aim_dir, c_white, _alpha);

// escudo
if (defending){
	draw_set_alpha(0.3);
	draw_circle_colour(x,y,36,c_aqua,c_aqua, false);
	draw_set_alpha(1);
	draw_circle_colour(x,y,36,c_aqua,c_aqua,true);
}


if (hit_timer > 0) {
    var _p    = 1 - hit_timer / hit_time;
    var _head = aim_dir + 360 * _p;
    var _tail = _head - 90;
    var _alpha2 = 1 - _p;

    draw_primitive_begin(pr_trianglestrip);
    for (var _a = _tail; _a <= _head; _a += 10) {
        draw_vertex_color(x + lengthdir_x(hit_radius - 8, _a), y + lengthdir_y(hit_radius - 8, _a), c_white, _alpha2);
        draw_vertex_color(x + lengthdir_x(hit_radius, _a),     y + lengthdir_y(hit_radius, _a),     c_white, _alpha2);
    }
    draw_primitive_end();
	if (hit_timer > 0) draw_circle_color(x, y, hit_radius, c_yellow, c_yellow, true);
}