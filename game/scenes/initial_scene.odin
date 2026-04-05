package scenes

import rl "vendor:raylib"

InitialSceneData :: struct {
	bird_texture: rl.Texture2D,
	font:         rl.Font,
}

INITIAL_SCENE :: Scene {
	on_enter_user_data  = initial_scene_enter,
	on_exit_user_data   = initial_scene_exit,
	on_update_user_data = initial_scene_update,
	on_render_user_data = initial_scene_render,
}

initial_scene_enter :: proc(user_data: ^UserData) {
	user_data^ = new_clone(
		InitialSceneData {
			bird_texture = rl.LoadTexture("assets/Player/StyleBird1/Bird1-1.png"),
			font = rl.LoadFont("assets/Fonts/BoldPixels.ttf"),
		},
	)
}

initial_scene_exit :: proc(user_data: ^UserData) {
	data := cast(^InitialSceneData)user_data^
	rl.UnloadTexture(data.bird_texture)
	rl.UnloadFont(data.font)

	free(user_data^)
}

initial_scene_update :: proc(user_data: UserData) {
}

initial_scene_render :: proc(user_data: UserData) {
	data := cast(^InitialSceneData)user_data

	rl.DrawTextEx(data.font, "Texto Tope", {0, 0}, 64, 8, rl.WHITE)
}
