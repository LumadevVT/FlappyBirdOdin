package states

StartState :: struct {}

PlayingState :: struct {}

DeadState :: struct {}

GameStateData :: union #no_nil {
	StartState,
	PlayingState,
	DeadState,
}
