if (room == rm_menu and keyboard_check_pressed(vk_enter)) room_goto(rm_nivel_1);
if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());