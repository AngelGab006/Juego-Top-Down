hspd = 0
vspd = 0
spd = 0 
input_lock = 0;
run_spd = 4

input = {x:0, y:0, hit:false, shoot:false, defend:false, aim_x: 0, aim_y: 0}

function get_input(){
	var _right = keyboard_check(vk_right) or keyboard_check(ord("D"));
	var _left = keyboard_check(vk_left)  or keyboard_check(ord("A"));
	var _down = keyboard_check(vk_down)  or keyboard_check(ord("S"));
	var _up = keyboard_check(vk_up)    or keyboard_check(ord("W"));
	
	return {
		x: _right - _left,
		y: _down - _up,
		hit: keyboard_check_pressed(vk_space),
		shoot: mouse_check_button(mb_left),
		defend: keyboard_check(vk_shift),
		aim_x: mouse_x,
		aim_y: mouse_y
	};
}

// apuntado
aim_dir = 0;
anim_timer = 0;
image_speed = 0;

// disparo
shoot_cd = 0;
shoot_cd_max = 0.25 * game_get_speed(gamespeed_fps);
bullet_spd = 10;
bullet_dmg = 1;

// golpe
hit_radius = 56;
hit_time = ceil(0.2 * game_get_speed(gamespeed_fps));
hit_timer = 0;
hit_cd = 0;
hit_cd_max = 0.5 * game_get_speed(gamespeed_fps);
hit_damage = 3;
swing_id = 0;

// vida
hp_ = 10
hp_max = 10;
blink_time = 0.6 * game_get_speed(gamespeed_fps);
blink_timer = 0;

// Escudo
shield = 100;
shield_max = 100;
defending = false;
shield_broken = false;
shield_drain = 0.4;
shield_block_cost = 15;
shield_regen = 0.5;
shield_delay = 0;
shield_delay_max = 0.5 * game_get_speed(gamespeed_fps);
shield_break_delay = 1.5 * game_get_speed(gamespeed_fps);

function take_damage(_amount, _pierce = false) {
	if (!_pierce) {
		if (blink_timer > 0) return false;

		if (defending) {
			shield -= _amount * shield_block_cost;
			shield_delay = shield_delay_max;
		if (shield <= 0) {
				shield = 0;
				shield_broken = true;
				shield_delay = shield_break_delay;
            }
			return false;
        }
    }

	hp_ -= _amount;
	blink_timer = blink_time;

	var _snd = asset_get_index("snd_recibe_hit");
	if (_snd != -1) audio_play_sound(_snd, 1, false);

	return true;
}
