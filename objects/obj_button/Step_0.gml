var hover = position_meeting(mouse_x,mouse_y,id);
image_blend = hover ? c_white : make_colour_rgb(150,140,190);

if (hover and mouse_check_button_released(mb_left)){
	scr_menu(action);
}