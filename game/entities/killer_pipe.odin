package entities

import "core:fmt"
import rl "vendor:raylib"

PipeSprite :: struct {
	head: rl.Rectangle,
	body: rl.Rectangle,
}

KillerPipe :: struct {
	sprite:          rl.Texture2D,
	collision_rects: [2]rl.Rectangle,
	gap_position:    rl.Vector2,
	gap_size:        f32,
	passed_through:  bool,
}

DEBUG_SCALE :: 3.0

spawn_killer_pipe :: proc(y_pos: f32) -> KillerPipe {
	new_pipe := KillerPipe {
		sprite         = rl.LoadTexture("assets/Tiles/Style 1/PipeStyle1.png"),
		gap_position   = {f32(rl.GetRenderWidth() + 80), y_pos},
		gap_size       = 70.0,
		passed_through = false,
	}

	new_pipe.collision_rects = {
		rl.Rectangle {
			x = new_pipe.gap_position.x - 32 * DEBUG_SCALE,
			y = new_pipe.gap_position.y + new_pipe.gap_size,
			width = 32 * DEBUG_SCALE,
			height = f32(rl.GetRenderHeight()) - (new_pipe.gap_position.y + new_pipe.gap_size),
		},
		rl.Rectangle {
			x = new_pipe.gap_position.x - 32 * DEBUG_SCALE,
			y = 0,
			width = 32 * DEBUG_SCALE,
			height = new_pipe.gap_position.y - new_pipe.gap_size,
		},
	}

	return new_pipe
}

unload_killer_pipe :: proc(pipe: ^KillerPipe) {
	rl.UnloadTexture(pipe.sprite)
}

update_killer_pipe :: proc(pipe: ^KillerPipe) {
	pipe.gap_position.x -= 120.0 * rl.GetFrameTime()

	pipe.collision_rects = {
		rl.Rectangle {
			x = pipe.gap_position.x - 12 * DEBUG_SCALE,
			y = pipe.gap_position.y + pipe.gap_size,
			width = 24 * DEBUG_SCALE,
			height = f32(rl.GetRenderHeight()) - (pipe.gap_position.y + pipe.gap_size),
		},
		rl.Rectangle {
			x = pipe.gap_position.x - 12 * DEBUG_SCALE,
			y = 0,
			width = 24 * DEBUG_SCALE,
			height = pipe.gap_position.y - pipe.gap_size,
		},
	}
}

render_killer_pipe :: proc(pipe: ^KillerPipe) {
	body_npatch_info := rl.NPatchInfo {
		source = rl.Rectangle{0, 16, 32, 80 - (16 * 2)},
		top    = 4,
		bottom = 4,
		left   = 0,
		right  = 0,
		layout = .NINE_PATCH,
	}

	render_upper_pipe(pipe, body_npatch_info)
	render_lower_pipe(pipe, body_npatch_info)

	// rl.DrawRectangleRec(pipe.collision_rects[0], rl.BEIGE)
	// rl.DrawRectangleRec(pipe.collision_rects[1], rl.BEIGE)
}

@(private = "file")
render_upper_pipe :: proc(pipe: ^KillerPipe, body_npatch_info: rl.NPatchInfo) {
	dest_head_rect := rl.Rectangle {
		x      = pipe.gap_position.x,
		y      = pipe.gap_position.y + pipe.gap_size + 16 * DEBUG_SCALE,
		width  = 32 * DEBUG_SCALE,
		height = 16 * DEBUG_SCALE,
	}

	height_to_bottom := f32(rl.GetRenderHeight()) - (pipe.gap_position.y + pipe.gap_size)

	dest_body_rect := rl.Rectangle {
		x      = pipe.gap_position.x,
		y      = pipe.gap_position.y + pipe.gap_size,
		width  = 32 * DEBUG_SCALE,
		height = height_to_bottom,
	}

	rl.DrawTextureNPatch(
		pipe.sprite,
		body_npatch_info,
		dest_body_rect,
		{dest_body_rect.width / 2.0, 0},
		0,
		rl.WHITE,
	)

	rl.DrawTexturePro(
		pipe.sprite,
		{0, 0, 32, 16},
		dest_head_rect,
		{dest_head_rect.width / 2.0, dest_head_rect.height},
		0,
		rl.WHITE,
	)
}

@(private = "file")
render_lower_pipe :: proc(pipe: ^KillerPipe, body_npatch_info: rl.NPatchInfo) {
	dest_head_rect := rl.Rectangle {
		x      = pipe.gap_position.x,
		y      = pipe.gap_position.y - pipe.gap_size - 16 * DEBUG_SCALE,
		width  = 32 * DEBUG_SCALE,
		height = 16 * DEBUG_SCALE,
	}

	height_to_top := pipe.gap_position.y - pipe.gap_size - dest_head_rect.height

	dest_body_rect := rl.Rectangle {
		x      = pipe.gap_position.x,
		y      = pipe.gap_position.y - pipe.gap_size - dest_head_rect.height,
		width  = 32 * DEBUG_SCALE,
		height = height_to_top,
	}

	rl.DrawTextureNPatch(
		pipe.sprite,
		body_npatch_info,
		dest_body_rect,
		{dest_body_rect.width / 2.0, dest_body_rect.height},
		0,
		rl.WHITE,
	)

	rl.DrawTexturePro(
		pipe.sprite,
		{0, 80 - 16, 32, 16},
		dest_head_rect,
		{dest_head_rect.width / 2.0, 0},
		0,
		rl.WHITE,
	)
}
