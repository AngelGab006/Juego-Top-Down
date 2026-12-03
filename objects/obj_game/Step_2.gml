if (instance_exists(obj_player)){
	var _cx = clamp(obj_player.x - VIEW_W / 2, 0, room_width- VIEW_W);
	var _cy = clamp(obj_player.y - VIEW_H / 2, 0, room_height- VIEW_H);
	camera_set_view_pos(cam,_cx,_cy);
}