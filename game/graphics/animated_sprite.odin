package graphics

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

AnimatedSprite :: struct {
	spritesheet: rl.Texture2D,
	frames: [dynamic]rl.Rectangle,
	fps: uint,
	current_frame: uint,
	stop_frame: uint,
	completed: bool,
	loop: bool,
}

print_frames :: proc(frames: ^[dynamic]rl.Rectangle) {
	for frame, index in frames {
		fmt.printfln("Frame %v: {{ ", index+1, flush = false)
		fmt.printfln("	x: %v,", frame.x, flush = false)
		fmt.printfln("	y: %v,", frame.y, flush = false)
		fmt.printfln("	width: %v,", frame.width, flush = false)
		fmt.printfln("	height: %v,", frame.height, flush = false)
		fmt.printfln("}};")
	}
}

load_animated_sprite :: proc(filepath: string, rect: rl.Rectangle, v_frames, h_frames: uint, fps: uint = 4) -> ^AnimatedSprite {
	c_path := strings.clone_to_cstring(filepath)
	defer delete(c_path)

	new_sprite := AnimatedSprite {
		spritesheet = rl.LoadTexture(c_path),
		frames = make([dynamic]rl.Rectangle, 4),
		fps = fps,
		current_frame = 0,
	}

	for row in 0..<v_frames {
		for col in 0..<h_frames {
			frame_rect := &new_sprite.frames[row * h_frames + col]

			frame_rect^ = rl.Rectangle {
				x = 0 + rect.width * f32(col),
				y = 0 + rect.height * f32(row),
				width = rect.width,
				height = rect.height,
			}
		}
	}

	// print_frames(&new_sprite.frames)

	return new_clone(new_sprite)
}

play_animation :: proc(sprite: ^AnimatedSprite, fps: uint, loop: bool = false, stop_frame: uint = 0.0) {
	if !sprite.completed {
		return
	}

	sprite.completed = false
	sprite.fps = fps
	sprite.loop = loop
	sprite.stop_frame = stop_frame
	sprite.current_frame = 0
}

unload_animated_sprite :: proc(sprite: ^^AnimatedSprite) {
	if sprite == nil || sprite^ == nil do return;

	delete(sprite^.frames)
	free(sprite^)
	sprite^ = nil
}

render_animated_sprite :: proc(sprite: ^AnimatedSprite, position: rl.Vector2, scale: f32 = 1.0, rotation: f32 = 0.0) {
	dest := rl.Rectangle {
		x = position.x,
		y = position.y,
		width = sprite.frames[sprite.current_frame].width * scale,
		height = sprite.frames[sprite.current_frame].height * scale,
	}

	@(static)
	counter := f32(0)
	if !sprite.completed {
		counter += rl.GetFrameTime()
	}

	if counter >= 1.0 / f32(sprite.fps) {
		sprite.current_frame += 1

		if sprite.current_frame >= len(sprite.frames) {
			if sprite.loop {
				sprite.current_frame = 0
			} else {
				sprite.current_frame = sprite.stop_frame
				sprite.completed = true
			}
		}

		counter = 0.0
	}

	rl.DrawTexturePro(
		sprite.spritesheet,
		sprite.frames[sprite.current_frame],
		dest,
		rl.Vector2{dest.width / 2.0, dest.height / 2.0},
		rotation,
		rl.WHITE
	)
}
