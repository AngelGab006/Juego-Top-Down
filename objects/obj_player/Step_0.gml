input = get_input();

var moveX = input.x;
var moveY = input.y;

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

if (hp_ <= 0) {
    instance_destroy();
}

// Orientacion de apuntado
aim_dir = point_direction(x,y,input.aim_x, input.aim_y);

if (spd > 0){
	anim_timer++;
	image_index = 1 + ((anim_timer div 8) mod 2);
} else {
	anim_timer = 0;
	image_index = 0;
}
