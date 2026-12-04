event_inherited();
tipo = "A";

think = function() {
    // Poca vida
    if (state == "heal") {
        if (do_heal()) state = "idle";
        return;
    }
    if (try_heal()) return;

    switch (state) {
        case "idle":
            stop_moving();
            path_timer = 0;
            if (is_in_view and dist_to_player <= follow_threshold) {
                start_follow();
                state = "follow";
            }
            break;

        case "follow":
            if (do_follow()) state = "idle";
            if (is_in_view and dist_to_player <= attack_threshold) state = "attack";
            break;

        case "attack":
            stop_moving();
            melee_hit();
            if (dist_to_player > attack_threshold) state = "idle";
            break;
    }
}