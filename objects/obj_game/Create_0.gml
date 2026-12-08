// Al volver a rm_menu se crearía un segundo obj_game; si ya hay uno, este se destruye
if(instance_number(obj_game) > 1){
	instance_destroy();
	exit;
}

persistent = true;
global.grid = -1;
global.game_state = "menu";
global.mode = "humano";
global.current_level = 1;
global.enemy_total = 0;
global.level_rooms = [rm_nivel_1, rm_nivel_2, rm_nivel_3, rm_nivel_AI_1, rm_nivel_AI_2, rm_nivel_AI_3, rm_nivel_AI_4, rm_nivel_AI_5, rm_nivel_AI_6, rm_nivel_AI_7, rm_nivel_AI_8, rm_nivel_AI_9, rm_nivel_AI_10];
global.end_timer = 0;
end_sel = 0;
end_prev = 0;
end_delay = 0;
end_mx = -1;
end_my = -1;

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
