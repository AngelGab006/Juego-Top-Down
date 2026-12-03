hspd = 0
vspd = 0
spd = 0 

hp_ = 10
run_spd = 4

input = {x:0, y:0, hit:false, shoot:false, defend:false, aim_x: 0, aim_y: 0}

function get_input(){
	var _x = keyboard_check(vk_right) - keyboard_check(vk_left);
	var _y = keyboard_check(vk_down) - keyboard_check(vk_up);
	
	return {
		x: _x,
		y: _y,
		hit: keyboard_check_pressed(vk_space),
		shoot: mouse_check_button(mb_left),
		defend: keyboard_check(vk_shift),
		aim_x: mouse_x,
		aim_y: mouse_y
	};
}

aim_dir = 0;
anim_timer = 0;
image_speed = 0;