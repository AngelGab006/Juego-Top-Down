view_enabled = true;
view_visible[0] = true;
view_camera[0] = cam;
view_wport[0] = VIEW_W;
view_hport[0] = VIEW_H;
camera_set_view_size(cam, VIEW_W, VIEW_H);
camera_set_view_pos(cam, 0, 0);

if (instance_exists(obj_wall) or instance_exists(obj_spike)) build_grid();
if (room_is_level()) global.enemy_total = instance_number(obj_enemy);