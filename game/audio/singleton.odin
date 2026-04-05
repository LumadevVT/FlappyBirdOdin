package audio

import "base:intrinsics"
import "core:strings"
import rl "vendor:raylib"

@(private)
loaded_sounds: map[GameSFX]rl.Sound


init_audio_singleton :: proc() {
	loaded_sounds = make(map[GameSFX]rl.Sound)
	for filepath, key in SFX_LIST {
		loaded_sounds[key] = rl.LoadSound(
			strings.clone_to_cstring(filepath, context.temp_allocator),
		)
	}
}

close_audio_singleton :: proc() {
	for sound_name in loaded_sounds {
		rl.UnloadSound(loaded_sounds[sound_name])
	}
	delete(loaded_sounds)
}

play_sound :: proc(name: GameSFX, volume := f32(0.5), panning := f32(0.5)) {
	rl.SetSoundPan(loaded_sounds[name], panning)
	rl.SetSoundVolume(loaded_sounds[name], volume)

	rl.PlaySound(loaded_sounds[name])

	rl.SetSoundPan(loaded_sounds[name], 0.5)
	rl.SetSoundVolume(loaded_sounds[name], 1.0)
}
