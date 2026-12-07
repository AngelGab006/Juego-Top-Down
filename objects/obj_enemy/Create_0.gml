/// @description Tiene todos los atributos generales de todos los enemigos

hspd = 0;
vspd = 0;
spd = 0

hp_max = 10;
hp_ = hp_max;
tipo = "base";

dist_to_player = room_width;
dir_to_player = 0;
is_in_view = false;

follow_threshold = 400;
attack_threshold = 100;
shooting_speed = 6;
attack_time = 1 * game_get_speed(gamespeed_fps);

state = "idle";

ai_xinput = 0;
ai_yinput = 0;
run_spd = 3;

aim_dir = 0;
anim_timer = 0;
image_speed = 0;
last_swing = -1;

// Escudo
defending = false;
shield = 100;
shield_max = 100;
shield_broken = false;
shield_drain = 0.4;
shield_block_cost = 15;
shield_regen = 0.5;
shield_delay = 0;
shield_delay_max = 0.5 * game_get_speed(gamespeed_fps);
shield_break_delay = 1.5 * game_get_speed(gamespeed_fps);

// Buscar poción
low_hp_ratio = 0.4;
potion_id = noone;
heal_block = 0;

// pathfinding
path = path_add();
path_idx = 0;
path_valid = false;
path_timer = 0;
cell_size = CELL;

last_known_x = x;
last_known_y = y;
arrive_dist = 8;
last_known_dir = 0;
has_dir = false;
inertia_done = false;
inertia_time = 2 * game_get_speed(gamespeed_fps);
inertia_dist = 256;
inertia_timer = 0;

// Metodos

// inputs
function get_input(){
	var _has_p = instance_exists(obj_player);
	return {
		x: ai_xinput,
		y: ai_yinput,
		hit: false,
		shoot: false,
		defend: defending,
		aim_x: _has_p ? obj_player.x : x,
		aim_y: _has_p ? obj_player.y : y
	};	
}

// utilidades 
function mp_grid_get_cell_width_safe()  { return room_width  div cell_size; }
function mp_grid_get_cell_height_safe() { return room_height div cell_size; }

// Devuelve [x, y] de una celda libre cercana (o undefined si no hay)
function get_free_pos(_x, _y) {
    var _cs = cell_size;
    var _cx = clamp(_x div _cs, 0, mp_grid_get_cell_width_safe() - 1);
    var _cy = clamp(_y div _cs, 0, mp_grid_get_cell_height_safe() - 1);

    if (mp_grid_get_cell(global.grid, _cx, _cy) == 0) return [_x, _y];

    for (var _r = 1; _r <= 3; _r++) {
        for (var _dx = -_r; _dx <= _r; _dx++) {
            for (var _dy = -_r; _dy <= _r; _dy++) {
                if (max(abs(_dx), abs(_dy)) != _r) continue;
                var _nx = _cx + _dx;
                var _ny = _cy + _dy;
                if (_nx < 0 or _ny < 0 or _nx >= mp_grid_get_cell_width_safe() or _ny >= mp_grid_get_cell_height_safe()) continue;
                if (mp_grid_get_cell(global.grid, _nx, _ny) == 0) {
                    return [_nx * _cs + _cs / 2, _ny * _cs + _cs / 2];
                }
            }
        }
    }
    return undefined;
}

// Línea de visión
function has_line_of_sight(_tx, _ty) {
    var _hw = (bbox_right - bbox_left) / 2 - 1;
    var _dir = point_direction(x, y, _tx, _ty);
    var _ox = lengthdir_x(_hw, _dir + 90);
    var _oy = lengthdir_y(_hw, _dir + 90);

    return !collision_line(x, y, _tx, _ty, obj_wall, false, true)
       and !collision_line(x + _ox, y + _oy, _tx + _ox, _ty + _oy, obj_wall, false, true)
       and !collision_line(x - _ox, y - _oy, _tx - _ox, _ty - _oy, obj_wall, false, true);
}

// Calcula la ruta y prepara el índice
function recalc_path(_gx, _gy) {
    var _start = get_free_pos(x, y);
    var _goal  = get_free_pos(_gx, _gy);
    path_valid = false;
    if (_start == undefined or _goal == undefined) return;

    if (mp_grid_path(global.grid, path, _start[0], _start[1], _goal[0], _goal[1], false)) {
        var _n = path_get_number(path);
        path_idx = (_n > 1) ? 1 : 0;

        if (_n > 2) {
            var _p1x = path_get_point_x(path, 1), _p1y = path_get_point_y(path, 1);
            var _p2x = path_get_point_x(path, 2), _p2y = path_get_point_y(path, 2);
            if (point_distance(x, y, _p2x, _p2y) < point_distance(_p1x, _p1y, _p2x, _p2y)) {
                path_idx = 2;
            }
        }
        path_valid = true;
    }
}

function get_inertia_point(_x, _y, _dir, _max) {
	var _w = mp_grid_get_cell_width_safe();
	var _h = mp_grid_get_cell_height_safe();
	var _best = undefined;

	for (var _d = 16; _d <= _max; _d += 16) {
        // miramos un poco más adelante (24 px) para no frenar pegado a la pared
		var _lx = _x + lengthdir_x(_d + 24, _dir);
		var _ly = _y + lengthdir_y(_d + 24, _dir);
		var _cx = _lx div cell_size;
		var _cy = _ly div cell_size;

		if (_lx < 0 or _ly < 0 or _cx >= _w or _cy >= _h) break;
		if (mp_grid_get_cell(global.grid, _cx, _cy) != 0) break;

		_best = [_x + lengthdir_x(_d, _dir), _y + lengthdir_y(_d, _dir)];
	}
	return _best;
}

// Comportamientos
function stop_moving() {
    ai_xinput = 0;
    ai_yinput = 0;
}

function start_follow() {
    last_known_x = obj_player.x;
    last_known_y = obj_player.y;
    inertia_done = false;
}

// Persigue al jugador, o su último punto conocido, con pathfinding e inercia.
function do_follow() {
    var _sees = is_in_view and dist_to_player <= follow_threshold;
    if (_sees) {
        last_known_x = obj_player.x;
        last_known_y = obj_player.y;
        has_dir = (obj_player.spd > 0);
        if (has_dir) last_known_dir = point_direction(0, 0, obj_player.hspd, obj_player.vspd);
        inertia_done = false;
    }

    var _tx, _ty;
    var _giveup = false;

    if (has_line_of_sight(last_known_x, last_known_y)) {
        path_valid = false;
        path_timer = 0;
        _tx = last_known_x;
        _ty = last_known_y;
    } else {
        path_timer--;
        if (path_timer <= 0 or !path_valid) {
            path_timer = 20;
            recalc_path(last_known_x, last_known_y);
        }

        if (path_valid) {
            _tx = path_get_point_x(path, path_idx);
            _ty = path_get_point_y(path, path_idx);

            if (point_distance(x, y, _tx, _ty) <= run_spd + 2) {
                if (path_idx < path_get_number(path) - 1) {
                    path_idx++;
                    _tx = path_get_point_x(path, path_idx);
                    _ty = path_get_point_y(path, path_idx);
                }
            }
        } else {
            _tx = x;
            _ty = y;
            _giveup = true;
        }
    }

    if (point_distance(x, y, _tx, _ty) > 1) {
        var _dir = point_direction(x, y, _tx, _ty);
        ai_xinput = lengthdir_x(1, _dir);
        ai_yinput = lengthdir_y(1, _dir);
    } else {
        stop_moving();
    }

    var _arrived = point_distance(x, y, last_known_x, last_known_y) <= arrive_dist;

    if (inertia_done and !_sees) {
        inertia_timer--;
        if (inertia_timer <= 0) _giveup = true;
    }

    if (_arrived and !_sees) {
        if (has_dir and !inertia_done) {
            var _p = get_inertia_point(last_known_x, last_known_y, last_known_dir, inertia_dist);
            inertia_done = true;
            if (_p != undefined) {
                last_known_x  = _p[0];
                last_known_y  = _p[1];
                inertia_timer = inertia_time;
                path_valid    = false;
                path_timer    = 0;
            } else {
                _giveup = true;
            }
        } else {
            _giveup = true;
        }
    }

    return _giveup;
}

// Golpe cuerpo a cuerpo
function melee_hit() {
    if (!alarm_get(0)) {
        obj_player.take_damage(1);
        alarm_set(0, attack_time);
    }
}

// Disparo al jugador
function shoot_at_player() {
    if (!alarm_get(0)) {
        var _b = instance_create_depth(x + lengthdir_x(28, dir_to_player), y + lengthdir_y(28, dir_to_player), depth, obj_projectile);
        _b.speed = shooting_speed;
        _b.direction = dir_to_player;
        _b.image_angle = dir_to_player;
        _b.team = "enemy";
        _b.owner = id;
        alarm_set(0, attack_time);
    }
}

// Entrada de daño
function take_damage(_amount, _pierce = false) {
    if (!_pierce and defending) {
        shield -= _amount * shield_block_cost;
        shield_delay = shield_delay_max;
        if (shield <= 0) {
            shield = 0;
            shield_broken = true;
            shield_delay = shield_break_delay;
        }
        return false;
    }
    hp_ -= _amount;
    return true;
}

// defender
function is_shield() {
    if (defending and (shield_broken or shield <= 0)) defending = false;

    if (defending) {
        shield -= shield_drain;
        shield_delay = shield_delay_max;
    } else if (shield_delay > 0) {
        shield_delay--;
    } else {
        shield = min(shield_max, shield + shield_regen);
    }

    if (shield <= 0) {
        shield = 0;
        defending = false;
        if (!shield_broken) shield_delay = shield_break_delay;
        shield_broken = true;
    }
    if (shield_broken and shield >= shield_max * 0.5) shield_broken = false;
}

// guardar posicion del jugador
function remember_player() {
	last_known_x = obj_player.x;
	last_known_y = obj_player.y;
	has_dir = (obj_player.spd > 0);
	if (has_dir) last_known_dir = point_direction(0, 0, obj_player.hspd, obj_player.vspd);
	inertia_done = false;
}

// Va hacia un punto 
function go_to(_gx, _gy) {
    var _tx = x;
    var _ty = y;
    var _fail = false;
    var _clear = has_line_of_sight(_gx, _gy) and !collision_line(x, y, _gx, _gy, obj_spike, false, true);

    if (_clear) {
        path_valid = false;
        path_timer = 0;
        _tx = _gx;
        _ty = _gy;
    } else {
        path_timer--;
        if (path_timer <= 0 or !path_valid) {
            path_timer = 20;
            recalc_path(_gx, _gy);
        }

        if (path_valid) {
            _tx = path_get_point_x(path, path_idx);
            _ty = path_get_point_y(path, path_idx);

            if (point_distance(x, y, _tx, _ty) <= run_spd + 2) {
                if (path_idx < path_get_number(path) - 1) {
                    path_idx++;
                    _tx = path_get_point_x(path, path_idx);
                    _ty = path_get_point_y(path, path_idx);
                }
            }
        } else {
            _fail = true;
        }
    }

    if (point_distance(x, y, _tx, _ty) > 1) {
        var _dir = point_direction(x, y, _tx, _ty);
        ai_xinput = lengthdir_x(1, _dir);
        ai_yinput = lengthdir_y(1, _dir);
    } else {
        stop_moving();
    }
    return _fail;
}

// Buscar pocion
function try_heal() {
    if (heal_block > 0) heal_block--;
    if (state == "heal" or heal_block > 0) return false;
    if (hp_ > hp_max * low_hp_ratio or !instance_exists(obj_potion)) return false;

    potion_id  = instance_nearest(x, y, obj_potion);
    path_valid = false;
    path_timer = 0;
    state = "heal";
    return true;
}

// curarse
function do_heal() {
    if (!instance_exists(potion_id) or hp_ > hp_max * 0.6) {
        potion_id = noone;
        stop_moving();
        return true;
    }
    if (go_to(potion_id.x, potion_id.y)) {
        potion_id  = noone;
        heal_block = 3 * game_get_speed(gamespeed_fps);
        stop_moving();
        return true;
    }
    return false;
}

// Cerebro
// Versión base
think = function() {
    switch (state) {
        case "idle":
            stop_moving();
            path_timer = 0;
            if (is_in_view and dist_to_player <= follow_threshold) {
                start_follow();
                state = "follow";
            }
            break;

        case "follow":
            if (do_follow()) state = "idle";
            if (is_in_view and dist_to_player <= attack_threshold) state = "attack";
            break;

        case "attack":
            stop_moving();
            melee_hit();
            if (dist_to_player > attack_threshold) state = "idle";
            break;
    }
}