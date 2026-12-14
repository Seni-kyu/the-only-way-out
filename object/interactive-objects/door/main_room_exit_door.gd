extends Door

var music_has_been_play: bool = false

func open() -> void:
	super.open()

	if not music_has_been_play:
		MusicPlayer.play()
