package scenes

import "core:math"
import "game:audio"
import "game:entities"
import "game:scenes"
import rl "vendor:raylib"

BG_SCALE :: 3.0
GAME_TITLE :: "Flappy Gun(?)"

horizontal_position := f32(0.0)
SCROLL_SPEED :: 30

MainMenuData :: struct {
	background:       entities.Background,
	floor:            entities.DamnFloor,
	font:             rl.Font,
	transition_alpha: f32,
	in_transition:    bool,
}

MAIN_MENU_SCENE :: Scene {
	on_enter_user_data = proc(userdata: ^UserData) {
		data := MainMenuData {
			background       = entities.create_background(),
			floor            = entities.create_damn_floor(),
			font             = rl.LoadFontEx("assets/Fonts/BoldPixels.ttf", 80, nil, 0),
			transition_alpha = 0.01,
		}

		userdata^ = new_clone(data)
	},
	on_exit_user_data = proc(user_data: ^UserData) {
		data := cast(^MainMenuData)user_data^
		entities.destroy_background(&data.background)
		entities.destroy_damn_floor(&data.floor)
		rl.UnloadFont(data.font)
		free(user_data^)
	},
	on_update_user_data = proc(user_data: UserData) {
		data := cast(^MainMenuData)user_data

		// entities.update_background(&data.background)
		// entities.update_damn_floor(&data.floor)

		if rl.IsKeyPressed(.SPACE) && !data.in_transition {
			data.in_transition = true
			audio.play_sound(.Swoosh)
		}

		if !data.in_transition do return

		data.transition_alpha += 3.0 * (1.0 * rl.GetFrameTime())
		if data.transition_alpha >= 1.0 {
			change_scene("gameplay")
		}
	},
	on_render_user_data = proc(user_data: UserData) {
		data := cast(^MainMenuData)user_data

		entities.render_background(&data.background)
		entities.render_damn_floor(&data.floor)

		text_size := rl.MeasureTextEx(data.font, GAME_TITLE, 80, 8)
		center_pos := rl.Vector2{f32(rl.GetRenderWidth()) / 2.0, 200}

		final_pos := center_pos - (text_size / 2.0)

		draw_outlined_text(data.font, GAME_TITLE, final_pos, 80, 8, rl.RAYWHITE, 4, rl.DARKBROWN)

		rl.DrawRectangle(
			0,
			0,
			rl.GetRenderWidth(),
			rl.GetRenderHeight(),
			{rl.BLACK.r, rl.BLACK.g, rl.BLACK.b, u8(data.transition_alpha * 255)},
		)

	},
}

draw_outlined_text :: proc(
	font: rl.Font,
	text: cstring,
	position: rl.Vector2,
	fontSize, spacing: f32,
	color: rl.Color,
	outlineSize: f32,
	outlineColor: rl.Color,
) {
	rl.DrawTextEx(
		font,
		text,
		rl.Vector2{position.x - outlineSize, position.y - outlineSize},
		fontSize,
		spacing,
		outlineColor,
	)
	rl.DrawTextEx(
		font,
		text,
		rl.Vector2{position.x + outlineSize, position.y - outlineSize},
		fontSize,
		spacing,
		outlineColor,
	)
	rl.DrawTextEx(
		font,
		text,
		rl.Vector2{position.x - outlineSize, position.y + outlineSize},
		fontSize,
		spacing,
		outlineColor,
	)
	rl.DrawTextEx(
		font,
		text,
		rl.Vector2{position.x + outlineSize, position.y + outlineSize},
		fontSize,
		spacing,
		outlineColor,
	)
	rl.DrawTextEx(font, text, rl.Vector2{position.x, position.y}, fontSize, spacing, color)
}
