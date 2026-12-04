/// @description Insert description here
// You can write your code in this editor

hspd = 0
vspd = 0
spd = 0 

hp_ = 10
hp_max = 10


dist_to_player = room_width
dir_to_player = 0
is_in_view = false

follow_threshold = 400
attack_threshold = 100

shooting_speed = 6
last_swing = -1;

attack_time = 1 * room_speed

state = "idle"

ai_xinput = 0
ai_yinput = 0

run_spd = 3


function get_input(){
	var _has_p = instance_exists(obj_player);
	return {
		x: ai_xinput,
		y: ai_yinput,
		hit: false,
		shoot: false,
		defend: false,
		aim_x: _has_p ? obj_player.x : x,
		aim_y: _has_p ? obj_player.y : y
	};	
}
path = path_add();
path_idx = 0;
path_valid = false;
path_timer = 0;
cell_size = 64;
last_known_x = x;
last_known_y = y;
arrive_dist = 2;
last_known_dir = 0;
has_dir = false;
inertia_done = false;
inertia_time = 2 * room_speed;
inertia_dist = 256;
inertia_timer = 0;

// Devuelve [x, y] de una celda libre cercana (o undefined si no hay)
function get_free_pos(_x, _y) {
    var _cs = cell_size;
    var _cx = clamp(_x div _cs, 0, mp_grid_get_cell_width_safe() - 1);
    var _cy = clamp(_y div _cs, 0, mp_grid_get_cell_height_safe() - 1);

    if (mp_grid_get_cell(global.grid, _cx, _cy) == 0) return [_x, _y];

    for (var _r = 1; _r <= 3; _r++) {
        for (var _dx = -_r; _dx <= _r; _dx++) {
            for (var _dy = -_r; _dy <= _r; _dy++) {
                if (max(abs(_dx), abs(_dy)) != _r) continue; // solo el anillo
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

function mp_grid_get_cell_width_safe()  { return room_width  div cell_size; }
function mp_grid_get_cell_height_safe() { return room_height div cell_size; }

// Línea de visión con 3 rayos (centro + dos bordes) para no engancharse en esquinas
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

        // Si el siguiente nodo está "detrás" de mí, lo salto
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