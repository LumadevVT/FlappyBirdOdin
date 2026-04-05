package entities

import "core:fmt"
import "core:math"
import "game:audio"
import rl "vendor:raylib"

import "game:graphics"

FLAP_FORCE :: 8.0
GRAVITY :: 30.0

Bird :: struct {
	sprite:         ^graphics.AnimatedSprite,
	hit_sfx:        rl.Sound,
	collision_rect: rl.Rectangle,
	position:       rl.Vector2,
	rotation:       f32,
	vert_velocity:  f32,
	gravity:        int,
	flapped:        bool,
	alive:          bool,
}

create_bird :: proc() -> ^Bird {
	new_bird := Bird {
		sprite        = graphics.load_animated_sprite(
			"assets/Player/StyleBird1/Bird1-1.png",
			rl.Rectangle{0, 0, 16, 16},
			1,
			4,
			8,
		),
		position      = {100, f32(rl.GetRenderHeight()) / 2.0},
		gravity       = GRAVITY,
		alive         = true,
		vert_velocity = 0,
	}
	rl.SetSoundVolume(new_bird.hit_sfx, 0.5)
	new_bird.collision_rect = {
		x      = new_bird.position.x - 4 * 4,
		y      = new_bird.position.y - 4 * 4,
		width  = 8 * 4,
		height = 8 * 4,
	}

	return new_clone(new_bird)
}


delete_bird :: proc(bird: ^^Bird) {
	graphics.unload_animated_sprite(&bird^.sprite)
	free(bird^)
	bird^ = nil
}

update_bird :: proc(bird: ^Bird) {
	bird.flapped = false
	// Bird Falling
	bird.vert_velocity += f32(bird.gravity) * rl.GetFrameTime()

	if rl.IsKeyPressed(.SPACE) && bird.alive {
		bird.flapped = true
		bird.vert_velocity = -FLAP_FORCE
		audio.play_sound(.Wing)

		graphics.play_animation(bird.sprite, 16)
	}

	bird.vert_velocity = math.clamp(bird.vert_velocity, -10, 10)
	bird.position.y += bird.vert_velocity
	bird.collision_rect.x = bird.position.x - 4 * 4
	bird.collision_rect.y = bird.position.y - 4 * 4

	normal_vector := rl.Normalize(bird.vert_velocity, -1.0, 1.0)

	bird.rotation = math.clamp(normal_vector * 30, -20, 20)
}

render_bird :: proc(bird: ^Bird) {
	graphics.render_animated_sprite(bird.sprite, bird.position, 4, bird.rotation)
	when ODIN_DEBUG {
		rl.DrawRectangleRec(
			bird.collision_rect,
			{rl.DARKBLUE.r, rl.DARKBLUE.g, rl.DARKBLUE.b, 100},
		)
	}
}

kill_bird :: proc(bird: ^Bird) {
	audio.play_sound(.Hit)
	audio.play_sound(.Die)
	bird.alive = false
}
