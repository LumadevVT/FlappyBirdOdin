package entities

import rl "vendor:raylib"

Background :: struct {
	texture:  rl.Texture2D,
	position: rl.Vector2,
}

BACKGROUND_SCALE :: 3.0

create_background :: proc() -> Background {
	bg := Background {
		texture  = rl.LoadTexture("assets/Background/Background1.png"),
		position = {0, 0},
	}

	return bg
}

destroy_background :: proc(bg: ^Background) {
	rl.UnloadTexture(bg.texture)
}

update_background :: proc(bg: ^Background) {
	if bg.position.x < f32(-bg.texture.width) * BACKGROUND_SCALE {
		bg.position.x = 0
	}
	bg.position.x -= 120.0 * rl.GetFrameTime()
}

render_background :: proc(bg: ^Background) {
	rl.DrawTextureEx(bg.texture, bg.position, 0.0, BACKGROUND_SCALE, rl.WHITE)
	rl.DrawTextureEx(
		bg.texture,
		bg.position + {f32(bg.texture.width) * BACKGROUND_SCALE, 0.0},
		0.0,
		BACKGROUND_SCALE,
		rl.WHITE,
	)
}
