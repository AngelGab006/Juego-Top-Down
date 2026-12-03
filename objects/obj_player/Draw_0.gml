draw_sprite_ext(sprite_index, image_index,x,y,1,1,aim_dir,c_white,1);
if (hit_timer > 0) {
    var _p    = 1 - hit_timer / hit_time;
    var _head = aim_dir + 360 * _p;
    var _tail = _head - 90;
    var _alpha = 1 - _p;

    draw_primitive_begin(pr_trianglestrip);
    for (var _a = _tail; _a <= _head; _a += 10) {
        draw_vertex_color(x + lengthdir_x(hit_radius - 8, _a), y + lengthdir_y(hit_radius - 8, _a), c_white, _alpha);
        draw_vertex_color(x + lengthdir_x(hit_radius, _a),     y + lengthdir_y(hit_radius, _a),     c_white, _alpha);
    }
    draw_primitive_end();
	if (hit_timer > 0) draw_circle_color(x, y, hit_radius, c_yellow, c_yellow, true);
}