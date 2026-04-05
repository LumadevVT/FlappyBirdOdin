package scenes

import "core:fmt"
import "core:math"
import "game:audio"
import "game:scenes"
import "game:states"

import "game:entities"

import rl "vendor:raylib"

GameSceneData :: struct {
	background:       entities.Background,
	floor:            entities.DamnFloor,
	bird:             ^entities.Bird,
	pipe_manager:     ^entities.KillerPipeManager,
	state:            states.GameStateData,
	transition_alpha: f32,
	in_transition:    bool,
	score:            uint,
}

GAMEPLAY_SCENE :: Scene {
	on_enter_user_data  = gameplay_scene_enter,
	on_exit_user_data   = gameplay_scene_exit,
	on_update_user_data = gameplay_scene_update,
	on_render_user_data = gameplay_scene_render,
}
WEIRD_SHIT :: 10.0

@(private = "file")
gameplay_scene_enter :: proc(user_data: ^UserData) {
	data := GameSceneData {
		background       = entities.create_background(),
		floor            = entities.create_damn_floor(),
		state            = states.StartState{},
		bird             = entities.create_bird(),
		pipe_manager     = entities.create_killer_pipe_manager(),
		score            = 0,
		in_transition    = true,
		transition_alpha = 1.0,
	}

	user_data^ = new_clone(data)
}

@(private = "file")
gameplay_scene_exit :: proc(user_data: ^UserData) {
	state := cast(^GameSceneData)user_data^
	entities.delete_bird(&state.bird)
	entities.destroy_killer_pipe_manager(&state.pipe_manager)
	entities.destroy_background(&state.background)
	entities.destroy_damn_floor(&state.floor)
	free(user_data^)
}

@(private = "file")
gameplay_scene_update :: proc(user_data: UserData) {
	scene_data := cast(^GameSceneData)user_data

	if scene_data.bird.alive {
		entities.update_background(&scene_data.background)
		entities.update_damn_floor(&scene_data.floor)
	}

	switch state in scene_data.state {
	case states.StartState:
		start_state_update(scene_data)
	case states.PlayingState:
		playing_state_update(scene_data)
	case states.DeadState:
		dead_state_update(scene_data)
	}

	if scene_data.transition_alpha <= 0.1 {
		scene_data.transition_alpha = 0.0
		scene_data.in_transition = false
	}

	if !scene_data.in_transition do return

	scene_data.transition_alpha -= 2.0 * (1.0 * rl.GetFrameTime())

}

@(private = "file")
gameplay_scene_render :: proc(user_data: UserData) {
	scene_data := cast(^GameSceneData)user_data

	entities.render_background(&scene_data.background)
	entities.render_killer_pipes(scene_data.pipe_manager)

	entities.render_damn_floor(&scene_data.floor)

	entities.render_bird(scene_data.bird)

	switch state in scene_data.state {
	case states.StartState:

	case states.PlayingState:
		playing_state_render(scene_data)
		when ODIN_DEBUG {
			if !scene_data.bird.alive {
				rl.DrawText("It's dead!", 0, 0, 32, rl.BLACK)
			}
		}
	case states.DeadState:

	}

	rl.DrawRectangle(
		0,
		0,
		rl.GetRenderWidth(),
		rl.GetRenderHeight(),
		{rl.BLACK.r, rl.BLACK.g, rl.BLACK.b, u8(scene_data.transition_alpha * 255.0)},
	)
}

// START

@(private = "file")
start_state_update :: proc(scene_data: ^GameSceneData) {
	bird := scene_data.bird

	bird.position.y = bird.position.y + f32(math.sin(rl.GetTime() * WEIRD_SHIT))
	bird.rotation = 0

	if rl.IsKeyPressed(.SPACE) {
		scene_data.state = states.PlayingState{}
	}
}

// PLAYING

@(private = "file")
playing_state_update :: proc(scene_data: ^GameSceneData) {
	if !scene_data.bird.alive {
		scene_data.state = states.DeadState{}
	}

	entities.update_bird(scene_data.bird)
	entities.update_killer_pipe_manager(scene_data.pipe_manager)

	entities.check_bird_collision_with_pipe(scene_data.pipe_manager, scene_data.bird)
	if entities.bird_collided_with_damn_floor(&scene_data.floor, scene_data.bird) {
		entities.kill_bird(scene_data.bird)
	}

	if entities.bird_passed_pipe(scene_data.pipe_manager, scene_data.bird) {
		scene_data.score += 1
	}
}

@(private = "file")
playing_state_render :: proc(scene_data: ^GameSceneData) {
	rl.DrawText(
		fmt.ctprintf("Score: %v", scene_data.score),
		rl.GetRenderWidth() / 2,
		0,
		32,
		rl.BLACK,
	)
}

// DEAD

@(private = "file")
dead_state_update :: proc(scene_data: ^GameSceneData) {
	entities.update_bird(scene_data.bird)

	if rl.IsKeyPressed(.SPACE) {
		audio.play_sound(.Swoosh)
		scenes.change_scene("gameplay")
	}
}
