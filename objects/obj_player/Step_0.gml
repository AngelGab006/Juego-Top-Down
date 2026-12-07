if (global.game_state != "playing") exit;
input = get_input();

if (input_lock > 0) {
    input_lock--;
    input.shoot = false;
    input.hit   = false;
}

// defensa
defending = (input.defend and !shield_broken and shield > 0);

if (defending){
	shield -= shield_drain;
	shield_delay = shield_delay_max;
} else if (shield_delay > 0) {
	shield_delay--;
} else {
	shield = min(shield_max, shield + shield_regen);
}

if (shield <= 0){
	shield = 0;
	defending = false;
	if (!shield_broken) shield_delay = shield_break_delay;
	shield_broken = true;
}
if (shield_broken and shield >= shield_max *0.5) shield_broken = false;

// movimiento

var moveX = defending ? 0 : input.x;
var moveY = defending ? 0 : input.y;

// Normalizar
var _len = point_distance(0, 0, moveX, moveY);
if (_len > 0) {
    moveX /= _len;
    moveY /= _len;
}

hspd = moveX * run_spd;
vspd = moveY * run_spd;
spd  = point_distance(0, 0, hspd, vspd);

move_and_collide(hspd, 0, obj_wall);
move_and_collide(0, vspd, obj_wall);

// Orientacion de apuntado
aim_dir = point_direction(x,y,input.aim_x, input.aim_y);

// animacion
if (spd > 0){
	anim_timer++;
	image_index = 1 + ((anim_timer div 8) mod 2);
} else {
	anim_timer = 0;
	image_index = 0;
}

// disparo
if (shoot_cd > 0) shoot_cd--;
if (!defending and input.shoot and shoot_cd <=0){
	shoot_cd = shoot_cd_max;
	var _b = instance_create_depth(x + lengthdir_x(28, aim_dir), y + lengthdir_y(28, aim_dir), depth, obj_projectile);
	_b.speed = bullet_spd;
	_b.direction = aim_dir;
	_b.image_angle = aim_dir;
	_b.damage = bullet_dmg;
	_b.team = "player";
	_b.owner = id;
}

// golpe
if (hit_cd > 0) hit_cd--;
if (!defending and input.hit and hit_cd <= 0){
	hit_cd = hit_cd_max;
	hit_timer = hit_time;
	swing_id++;
}

if (hit_timer > 0){
	hit_timer--;
	with(obj_enemy){
		if (last_swing != other.swing_id and distance_to_point(other.x, other.y) <= other.hit_radius){
			last_swing = other.swing_id;
			take_damage(other.hit_damage);
		}
	}
}

// Parpadeo
if (blink_timer > 0) blink_timer--;

// muerte
if (hp_ <= 0) {
    instance_destroy();
}

if (keyboard_check_pressed(ord("R"))){
	room_restart();
}


