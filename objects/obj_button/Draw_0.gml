draw_self();

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_colour(c_white);
draw_text((bbox_left + bbox_right) / 2, (bbox_top + bbox_bottom)  / 2, lable);

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_colour(c_white);