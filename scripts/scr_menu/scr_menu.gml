function start_level(_n){
	global.current_level = _n;
	global.game_state = "playing";
	global.end_timer = 0;
	room_goto(global.level_rooms[_n - 1]);
}

function scr_menu(_a){
	switch (_a){
		case "mode_humano": 
			global.mode = "humano";
			room_goto(rm_menu_humano);
			break;
		case "mode_ia": 
			global.mode = "ia";
			room_goto(rm_menu_AI);
			break;
		case "quit":
			game_end();
			break;
		case "back":
			global.game_state = "menu";
			room_goto(rm_menu);
			break;
		case "level_1":
			start_level(1);
			break;
		case "level_2":
			start_level(2);
			break;
		case "level_3":
			start_level(3);
			break;
	}
}
function game_pause() {
    if (global.game_state != "playing") return;
    global.game_state = "paused";
    with (obj_projectile) {          // congela las balas en vuelo
        saved_speed = speed;
        speed = 0;
    }
}

function game_resume() {
    if (global.game_state != "paused") return;
    global.game_state = "playing";
    with (obj_projectile) speed = saved_speed;
    if (instance_exists(obj_player)) obj_player.input_lock = PANEL_INPUT_FR;
}