extends RefCounted
## Shared reach rule for objects along the north wall.
##
## The old mural zone was 258x178 = 45924 px². Its 60%-smaller replacement is
## 266x69 = 18354 px² (39.96%, i.e. area reduced by 60.04%). Instead of shrinking
## around the old centre (which left a non-interactive pocket right in front of the
## mural), the zone keeps the object's full horizontal coverage plus an 8 px side
## margin and anchors its near edge at the wall base (y=124). With the north-wall
## collider the closest feet position is y=152, which is inside the 124..193 band;
## only moving farther down the room leaves it. Future north-wall interactables
## should call wall_zone_for_span() with their own horizontal visual span.
const NORTH_FLOOR_Y := 124.0
const FORWARD_DEPTH := 69.0
const SIDE_MARGIN := 8.0


static func wall_zone_for_span(x_min: float, x_max: float) -> Rect2:
	return Rect2(x_min - SIDE_MARGIN, NORTH_FLOOR_Y,
		(x_max - x_min) + SIDE_MARGIN * 2.0, FORWARD_DEPTH)
