// Al volver a rm_menu se crearía un segundo obj_game; si ya hay uno, este se destruye
if(instance_number(obj_game) > 1){
	instance_destroy();
	exit;
}

persistent = true;
global.grid = -1;
room = rm_menu;

cam = camera_create_view(0,0,VIEW_W,VIEW_H);
surface_resize(application_surface,VIEW_W,VIEW_H);
display_set_gui_size(VIEW_W,VIEW_H);
window_set_size(VIEW_W*2,VIEW_H*2);

function build_grid(){
	if (global.grid != -1) mp_grid_destroy(global.grid);
	global.grid = mp_grid_create(0,0, room_width div CELL, room_height div CELL, CELL, CELL);
	mp_grid_add_instances(global.grid, obj_wall, false);
	mp_grid_add_instances(global.grid, obj_spike, false);
	
}
