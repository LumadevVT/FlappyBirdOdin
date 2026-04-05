package entities

import "core:fmt"
import "core:math/rand"
import "game:audio"
import "game:entities"
import rl "vendor:raylib"

BOTTOM_LIMIT :: 150

KillerPipeManager :: struct {
	pipe_list:    [dynamic]KillerPipe,
	scroll_speed: f32,
	counter:      f32,
}

create_killer_pipe_manager :: proc() -> ^KillerPipeManager {
	manager := KillerPipeManager {
		pipe_list = make([dynamic]KillerPipe, 0, 8),
	}
	append(
		&manager.pipe_list,
		spawn_killer_pipe(rand.float32_range(100.0, f32(rl.GetRenderHeight()) - BOTTOM_LIMIT)),
	)

	return new_clone(manager)
}

destroy_killer_pipe_manager :: proc(manager: ^^KillerPipeManager) {
	for &pipe in manager^.pipe_list {
		unload_killer_pipe(&pipe)
	}
	delete(manager^.pipe_list)
	free(manager^)
	manager^ = nil
}

update_killer_pipe_manager :: proc(manager: ^KillerPipeManager) {
	manager.counter += rl.GetFrameTime()

	if manager.counter >= 4.0 {
		manager.counter = 0.0
		append(
			&manager.pipe_list,
			spawn_killer_pipe(rand.float32_range(100.0, f32(rl.GetRenderHeight()) - BOTTOM_LIMIT)),
		)
	}

	for &pipe in manager.pipe_list {
		if pipe.gap_position.x < -40.0 {
			unload_killer_pipe(&pipe)
			pop_front(&manager.pipe_list)
			continue
		}
		update_killer_pipe(&pipe)
	}
}

render_killer_pipes :: proc(manager: ^KillerPipeManager) {
	for &pipe in manager.pipe_list {
		render_killer_pipe(&pipe)
	}
}

check_bird_collision_with_pipe :: proc(manager: ^KillerPipeManager, bird: ^Bird) {
	for pipe in manager.pipe_list {
		collided :=
			rl.CheckCollisionRecs(pipe.collision_rects[0], bird.collision_rect) ||
			rl.CheckCollisionRecs(pipe.collision_rects[1], bird.collision_rect)

		if collided {
			entities.kill_bird(bird)
		}
	}
}

bird_passed_pipe :: proc(manager: ^KillerPipeManager, bird: ^Bird) -> bool {
	if len(manager.pipe_list) <= 0 {
		return false
	}

	for index in 0 ..< len(manager.pipe_list) {
		pipe := &manager.pipe_list[index]

		if pipe.passed_through do continue

		// Pipe wasn't passed
		if pipe.gap_position.x > bird.position.x do return false

		// passed
		pipe.passed_through = true
		audio.play_sound(.Point)

		return true
	}

	return false
}
