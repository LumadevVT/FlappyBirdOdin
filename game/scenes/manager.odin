package scenes

import "base:intrinsics"
import rl "vendor:raylib"

UserData :: rawptr

// @(private)
// SceneInternal :: struct {
// 	scene_manager: ^SceneManager,
// }

Scene :: struct {
	user_data:           UserData,
	on_enter:            proc(),
	on_exit:             proc(),
	on_update:           proc(),
	on_render:           proc(),
	on_enter_user_data:  proc(user_data: ^UserData),
	on_exit_user_data:   proc(user_data: ^UserData),
	on_update_user_data: proc(user_data: UserData),
	on_render_user_data: proc(user_data: UserData),
}

SceneManager :: struct {
	scene_list:    map[string]Scene,
	current_scene: Scene,
}

@(private = "file")
global_scene_manager: SceneManager

init_manager :: proc() {
	global_scene_manager = SceneManager {
		scene_list = make(map[string]Scene),
	}
}

close_manager :: proc() {
	if global_scene_manager.current_scene.on_exit != nil {
		global_scene_manager.current_scene.on_exit()
	}
	if global_scene_manager.current_scene.on_exit_user_data != nil {
		global_scene_manager.current_scene.on_exit_user_data(
			&global_scene_manager.current_scene.user_data,
		)
	}
	delete(global_scene_manager.scene_list)
}

register_scene :: proc(name: string, scene: Scene) {
	global_scene_manager.scene_list[name] = scene
}

change_scene :: proc(name: string) {
	if global_scene_manager.current_scene.on_exit != nil {
		global_scene_manager.current_scene.on_exit()
	}

	if global_scene_manager.current_scene.on_exit_user_data != nil {
		global_scene_manager.current_scene.on_exit_user_data(
			&global_scene_manager.current_scene.user_data,
		)
	}

	if name in global_scene_manager.scene_list {
		global_scene_manager.current_scene = global_scene_manager.scene_list[name]

		if global_scene_manager.current_scene.on_enter != nil {
			global_scene_manager.current_scene.on_enter()
		}

		if global_scene_manager.current_scene.on_enter_user_data != nil {
			global_scene_manager.current_scene.on_enter_user_data(
				&global_scene_manager.current_scene.user_data,
			)
		}
	}
}

run_manager :: proc() {
	if global_scene_manager.current_scene.on_update != nil {
		global_scene_manager.current_scene.on_update()
	}

	if global_scene_manager.current_scene.on_update_user_data != nil {
		global_scene_manager.current_scene.on_update_user_data(
			global_scene_manager.current_scene.user_data,
		)
	}

	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)

	if global_scene_manager.current_scene.on_render != nil {
		global_scene_manager.current_scene.on_render()
	}

	if global_scene_manager.current_scene.on_render_user_data != nil {
		global_scene_manager.current_scene.on_render_user_data(
			global_scene_manager.current_scene.user_data,
		)
	}

	when ODIN_DEBUG {
		rl.DrawFPS(0, 0)
	}

	rl.EndDrawing()

	free_all(context.temp_allocator)
}
