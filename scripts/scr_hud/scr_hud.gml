function room_is_level(){
	return room == rm_nivel_1 or room == rm_nivel_2 or room == rm_nivel_3;
}

function draw_bar(_x, _y, _w, _h, _ratio, _col, _back) {
	_ratio = clamp(_ratio, 0, 1);
	draw_set_color(_back);
	draw_rectangle(_x, _y, _x + _w, _y + _h, false);
	draw_set_color(_col);
	if (_ratio > 0) draw_rectangle(_x, _y, _x + _w * _ratio, _y + _h, false);
	draw_set_color(c_white);
	draw_rectangle(_x, _y, _x + _w, _y + _h, true);
}