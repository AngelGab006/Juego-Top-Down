event_inherited();
tipo = "B";

hp_max = 8
hp_    = hp_max
attack_time    = 1.2 * game_get_speed(gamespeed_fps);
defend_distance = 130;

think = function() {
    stop_moving();

    var _near = is_in_view and dist_to_player <= defend_distance;

    if (_near and !shield_broken) {
        defending = true;
        state = "defend";
    } else if (is_in_view and dist_to_player <= follow_threshold) {
        defending = false;
        state = "ranged";
        shoot_at_player();
    } else {
        defending = false;
        state = "idle";
    }
}