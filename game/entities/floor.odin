package entities

import rl "vendor:raylib"

FLOOR_SCALE :: 3.0

DamnFloor :: struct {
	texture:        rl.Texture2D,
	collision_rect: rl.Rectangle,
	position:       rl.Vector2,
}

create_damn_floor :: proc() -> DamnFloor {
	new_floor := DamnFloor {
		texture = rl.LoadTexture("assets/Tiles/Style 1/SimpleStyle1.png"),
	}
	new_floor.position = rl.Vector2{0, f32(rl.GetRenderHeight()) - 24.0 * FLOOR_SCALE}
	new_floor.collision_rect = rl.Rectangle {
		x      = new_floor.position.x,
		y      = new_floor.position.y,
		width  = f32(rl.GetRenderWidth()),
		height = 24 * FLOOR_SCALE,
	}

	return new_floor
}

destroy_damn_floor :: proc(damn_floor: ^DamnFloor) {
	rl.UnloadTexture(damn_floor.texture)
}

update_damn_floor :: proc(damn_floor: ^DamnFloor) {
	if damn_floor.position.x < -16.0 * FLOOR_SCALE {
		damn_floor.position.x = 0
	}
	damn_floor.position.x -= 120.0 * rl.GetFrameTime()
}

render_damn_floor :: proc(damn_floor: ^DamnFloor) {
	src_rect := rl.Rectangle {
		x      = 0,
		y      = 80,
		width  = 16,
		height = 32,
	}
	dest_rect := rl.Rectangle {
		x      = damn_floor.position.x,
		y      = damn_floor.position.y,
		width  = src_rect.width * FLOOR_SCALE,
		height = src_rect.height * FLOOR_SCALE,
	}

	block_qty := rl.GetRenderWidth() / (16.0 * FLOOR_SCALE) + 1

	for block in 0 ..< block_qty {
		rl.DrawTexturePro(damn_floor.texture, src_rect, dest_rect, {0, 0}, 0.0, rl.WHITE)
		dest_rect.x += dest_rect.width
	}
}

bird_collided_with_damn_floor :: proc(damn_floor: ^DamnFloor, bird: ^Bird) -> bool {
	if rl.CheckCollisionRecs(damn_floor.collision_rect, bird.collision_rect) {
		bird.alive = false
		collision_rect := rl.GetCollisionRec(damn_floor.collision_rect, bird.collision_rect)
		bird.position.y -= collision_rect.height
		return true
	}
	return false
}
