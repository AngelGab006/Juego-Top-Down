if (other.hp_ < other.hp_max) {
	other.hp_ = min(other.hp_max, other.hp_ + heal);
	instance_destroy();
}