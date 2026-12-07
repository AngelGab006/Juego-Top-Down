event_inherited();
tipo = "C";

hp_max = 8;
hp_ = hp_max;
attack_time = 1.2 * game_get_speed(gamespeed_fps);

flee_dist = 220;
melee_dist = 70;
shoot_while_fleeing = true;

function get_flee_dir() {
    var _base = dir_to_player + 180;
    var _offs = [0, 45, -45, 90, -90];
    for (var _i = 0; _i < array_length(_offs); _i++) {
        var _a = _base + _offs[_i];
        var _px = x + lengthdir_x(48, _a);
        var _py = y + lengthdir_y(48, _a);
        if (_px < 0 or _py < 0 or _px > room_width or _py > room_height) continue;
        if (!collision_line(x, y, _px, _py, obj_wall,  false, true)
        and !collision_line(x, y, _px, _py, obj_spike, false, true)) {
            return _a;
        }
    }
    return -1;
}

think = function() {
    // Poca vidan
    if (state == "heal") {
        if (do_heal()) state = "idle";
        return;
    }
    if (try_heal()) return;

    switch (state) {
        case "idle":
            stop_moving();
            if (is_in_view and dist_to_player <= follow_threshold) {
                start_follow();
                state = "ranged";
            }
            break;

        case "follow":
            if (do_follow()) state = "idle";
            if (is_in_view and dist_to_player <= follow_threshold) state = "ranged";
            break;

        default:
            if (!is_in_view or dist_to_player > follow_threshold) {
                state = "follow";
                path_valid = false;
                path_timer = 0;
                break;
            }

            remember_player();

            if (dist_to_player <= melee_dist)        state = "attack";
            else if (dist_to_player <= flee_dist)    state = "flee";
            else if (state == "flee" and dist_to_player < flee_dist + 40) state = "flee";
            else                                     state = "ranged";

            // Actuar
            switch (state) {
                case "ranged":
                    stop_moving();
                    shoot_at_player();
                    break;

                case "flee":
                    var _d = get_flee_dir();
                    if (_d == -1) {
                        stop_moving();
                    } else {
                        ai_xinput = lengthdir_x(1, _d);
                        ai_yinput = lengthdir_y(1, _d);
                    }
                    if (shoot_while_fleeing) shoot_at_player();
                    break;

                case "attack":
                    stop_moving();
                    melee_hit();
                    break;
            }
            break;
    }
}