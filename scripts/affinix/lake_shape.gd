extends RefCounted
## Single shared shoreline definition for rendering, building checks and physics.
const CENTER := Vector2(992, 320)
const RADII := Vector2(160, 128)

static func radius_at(angle: float) -> float:
	# Keep pre-overhaul save positions/buildings safe against the original shore.
	if int(AffState.data.get("world_layout", 1)) < 2:
		return 1.0
	# Organic but bounded; sin harmonics preserve the left-hand fishing approach.
	return 1.0 + 0.035 * sin(3.0 * angle) + 0.025 * sin(5.0 * angle) + 0.015 * sin(7.0 * angle)

static func normalized_distance(p: Vector2) -> float:
	var v := (p - CENTER) / RADII
	return v.length() / radius_at(v.angle())

static func point(angle: float, factor: float = 1.0) -> Vector2:
	var r := radius_at(angle) * factor
	return CENTER + Vector2(cos(angle) * RADII.x, sin(angle) * RADII.y) * r
