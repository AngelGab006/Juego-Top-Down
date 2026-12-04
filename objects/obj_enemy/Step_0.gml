// sensores

if (instance_exists(obj_player)) {
    dist_to_player = point_distance(obj_player.x, obj_player.y, x, y);
    dir_to_player  = point_direction(x, y, obj_player.x, obj_player.y);
    is_in_view     = has_line_of_sight(obj_player.x, obj_player.y);
} else {
    state = "idle";
}

switch(state){
	
	case "idle":
		ai_xinput = 0
		ai_yinput = 0
		path_timer = 0
		if(!instance_exists(obj_player)){
			break;	
		}
		if(is_in_view and dist_to_player <= follow_threshold){
			last_known_x = obj_player.x;
			last_known_y = obj_player.y;
			inertia_done = false;
			state = "follow";	
		}
		break;
	
	case "ranged":
		ai_xinput = 0
		ai_yinput = 0
		if(!alarm_get(0)){
			var _bullet = instance_create_depth(x,y, depth, obj_projectile);
			_bullet.speed = shooting_speed;
			_bullet.direction = dir_to_player;
			_bullet.image_angle = _bullet.direction;
			_bullet.team = "enemy";
			_bullet.owner = id;
			alarm_set(0, attack_time)
		}
		if(dist_to_player > follow_threshold){
			state = "idle"	
		}
		break
		
	case "attack":
		ai_xinput = 0
		ai_yinput = 0
		if(!alarm_get(0)){
			obj_player.take_damage(1)
			alarm_set(0, attack_time)
		}
		if(dist_to_player > attack_threshold){
			state = "idle"	
		}
		break;
		
	case "follow":
		var _sees_player = is_in_view and dist_to_player <= follow_threshold;
		if (_sees_player){
			last_known_x = obj_player.x;
			last_known_y = obj_player.y;
			
			has_dir = (obj_player.spd > 0);
			if (has_dir) last_known_dir = point_direction(0,0, obj_player.hspd, obj_player.vspd);
			
			inertia_done = false;
		}
	    var _tx, _ty;

		if (has_line_of_sight(last_known_x, last_known_y)) {
		    // Línea libre hasta el punto: ir directo, sin pathfinding
		    path_valid = false;
		    path_timer = 0;
		    _tx = last_known_x;
		    _ty = last_known_y;
		} else {
		    // Recalcular ruta hacia el ÚLTIMO PUNTO CONOCIDO (no hacia el jugador)
		    path_timer--;
		    if (path_timer <= 0 or !path_valid) {
		        path_timer = 20;
		        recalc_path(last_known_x, last_known_y);
		    }

		    if (path_valid) {
		        _tx = path_get_point_x(path, path_idx);
		        _ty = path_get_point_y(path, path_idx);

		        // Llegué al nodo: paso al siguiente
		        if (point_distance(x, y, _tx, _ty) <= run_spd + 2) {
		            if (path_idx < path_get_number(path) - 1) {
		                path_idx++;
		                _tx = path_get_point_x(path, path_idx);
		                _ty = path_get_point_y(path, path_idx);
		            }
		        }
		    } else {
		        // No hay ruta posible: me rindo en vez de quedarme pegado
		        _tx = x;
		        _ty = y;
		        state = "idle";
		    }
		}

		if (point_distance(x, y, _tx, _ty) > 1) {
		    var _dir = point_direction(x, y, _tx, _ty);
		    ai_xinput = lengthdir_x(1, _dir);
		    ai_yinput = lengthdir_y(1, _dir);
		} else {
		    ai_xinput = 0;
		    ai_yinput = 0;
		}

		// Salidas de estado
		var _arrived = point_distance(x, y, last_known_x, last_known_y) <= arrive_dist;
		
		if (inertia_done and !_sees_player){
			inertia_timer--;
			if (inertia_timer <= 0) state = "idle"
		}
		
		if (_arrived and !_sees_player){
			if (has_dir and !inertia_done){
				 var _p = get_inertia_point(last_known_x, last_known_y, last_known_dir, inertia_dist);
				 inertia_done = true;
				 if (_p != undefined){
					last_known_x = _p[0];
					last_known_y = _p[1];
					inertia_timer = inertia_time;
					path_valid = false;
					path_timer = 0;
				 } else {
					state = "idle";
				 }
			} else {
				state = "idle";
			}
		}
		if (is_in_view and dist_to_player <= attack_threshold) state = "attack";
		break;	
	
}

var _in = get_input();
var moveX = _in.x;
var moveY = _in.y;

var _len = point_distance(0, 0, moveX, moveY);
if (_len > 1) { // solo normaliza si se pasa de 1; conserva velocidades menores
    moveX /= _len;
    moveY /= _len;
}

hspd = moveX * run_spd;
vspd = moveY * run_spd;
spd  = point_distance(0, 0, hspd, vspd);

move_and_collide(hspd, 0, obj_wall);
move_and_collide(0, vspd, obj_wall);

if(hp_ <= 0){
	instance_destroy()	
}
