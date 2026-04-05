package audio

GameSFX :: enum {
	Die,
	Hit,
	Point,
	Swoosh,
	Wing,
}

@(private)
@(rodata)
SFX_LIST := [GameSFX]string {
	.Die    = "assets/Audio/die.wav",
	.Hit    = "assets/Audio/hit.wav",
	.Point  = "assets/Audio/point.wav",
	.Swoosh = "assets/Audio/swoosh.wav",
	.Wing   = "assets/Audio/wing.wav",
}
