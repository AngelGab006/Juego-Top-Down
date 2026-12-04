if (DEBUG_INPUT){
	draw_text(20, 20,  "mov = (" + string(input.x) + ", " + string(input.y) + ")");
	draw_text(20, 40,  "golpe (Espacio) = "  + string(input.hit));
	draw_text(20, 60,  "disparo (clic) = "   + string(input.shoot));
	draw_text(20, 80,  "defensa (Shift) = "  + string(input.defend));
	draw_text(20, 100, "mouse = (" + string(round(input.aim_x)) + ", " + string(round(input.aim_y)) + ")");
	draw_text(20, 120, "hp = " + string(hp_));
	draw_text(20, 140, "escudo = " + string(round(shield)) + (shield_broken ? "  (ROTO)" : ""));
}