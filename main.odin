package main

import "core:fmt"
import "core:mem"
import "game:audio"
import rl "vendor:raylib"

import "game:scenes"

GameScenes :: enum {
	MainMenu,
	Gameplay,
	// Credits
}

GAME_SCENE_NAMES := [GameScenes]string {
	.MainMenu = "main_menu",
	.Gameplay = "gameplay",
}

GAME_SCENES := [GameScenes]scenes.Scene {
	.MainMenu = scenes.MAIN_MENU_SCENE,
	.Gameplay = scenes.GAMEPLAY_SCENE,
}
// AVAILABLE_SCENES :: []

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}

	rl.InitWindow(768, 768, "Flappy Gun")
	defer rl.CloseWindow()

	rl.InitAudioDevice()
	defer rl.CloseAudioDevice()

	audio.init_audio_singleton()
	defer audio.close_audio_singleton()

	rl.SetTargetFPS(60)

	scenes.init_manager()
	defer scenes.close_manager()

	for scene, scene_enum in GAME_SCENES {
		scenes.register_scene(GAME_SCENE_NAMES[scene_enum], scene)
	}
	scenes.change_scene(GAME_SCENE_NAMES[.MainMenu])

	for !rl.WindowShouldClose() {
		when ODIN_DEBUG {
			check_scene_changing_keys()
		}

		scenes.run_manager()
	}
}

check_scene_changing_keys :: proc() {
	if rl.IsKeyPressed(.ONE) {
		scenes.change_scene(GAME_SCENE_NAMES[.MainMenu])
	}

	if rl.IsKeyPressed(.TWO) {
		scenes.change_scene(GAME_SCENE_NAMES[.Gameplay])
	}
}
