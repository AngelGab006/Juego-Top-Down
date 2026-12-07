if (global.game_state != "playing") exit;
// Sensores
if (instance_exists(obj_player)) {
    dist_to_player = point_distance(obj_player.x, obj_player.y, x, y);
    dir_to_player = point_direction(x, y, obj_player.x, obj_player.y);
    is_in_view = has_line_of_sight(obj_player.x, obj_player.y);
    think();
} else {
    state = "idle";
    is_in_view = false;
	defending = false;
    stop_moving();
}

is_shield();

// Movimiento
var _in = get_input();
var moveX = _in.x;
var moveY = _in.y;

var _len = point_distance(0, 0, moveX, moveY);
if (_len > 1) {
    moveX /= _len;
    moveY /= _len;
}

hspd = moveX * run_spd;
vspd = moveY * run_spd;
spd  = point_distance(0, 0, hspd, vspd);

move_and_collide(hspd, 0, obj_wall);
move_and_collide(0, vspd, obj_wall);

// Orientacion
if (state != "idle" and is_in_view) aim_dir = dir_to_player;
else if (spd > 0) aim_dir = point_direction(0, 0, hspd, vspd);

if (spd > 0) {
    anim_timer++;
    image_index = 1 + ((anim_timer div 8) mod 2);
} else {
    anim_timer = 0;
    image_index = 0;
}

if (hp_ <= 0) instance_destroy();