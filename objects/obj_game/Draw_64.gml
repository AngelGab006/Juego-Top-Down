if (!room_is_level()) exit;

var _alive = instance_exists(obj_player);
var _hp    = _alive ? max(0, obj_player.hp_) : 0;
var _hpmax = _alive ? obj_player.hp_max : 1;
var _sh    = _alive ? obj_player.shield : 0;
var _shmax = _alive ? obj_player.shield_max : 1;
var _broken = _alive and obj_player.shield_broken;

// Vida
draw_bar(20, 20, 220, 18, _hp / _hpmax, c_red, c_dkgray);
draw_set_color(c_white);
draw_text(250, 20, "VIDA " + string(ceil(_hp)) + "/" + string(_hpmax));

// Escudo
draw_bar(20, 48, 220, 12, _sh / _shmax, _broken ? c_orange : c_aqua, c_dkgray);
draw_text(250, 46, _broken ? "ESCUDO ROTO" : "ESCUDO");

// Enemigos restantes
draw_set_halign(fa_right);
draw_text_transformed(VIEW_W - 20, 20, "ENEMIGOS " + string(instance_number(obj_enemy)) + "/" + string(global.enemy_total), 1.5, 1.5, 0);
draw_set_halign(fa_left);
draw_set_color(c_white);

var _kind = ui_panel_kind();
if (_kind != 0) draw_panel(_kind, end_sel);