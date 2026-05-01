
extends Node2D

var player := AudioStreamPlayer.new()
var generator := AudioStreamGenerator.new()
var playback
var phase := 0.0
var sample_hz := 44100.0
var volume := 0.4
var freq := 440.0
var bars = []

func _ready():
    add_child(player)
    generator.mix_rate = int(sample_hz)
    generator.buffer_length = 0.5
    player.stream = generator
    player.play()
    playback = player.get_stream_playback()
    for i in range(16):
        var c = ColorRect.new()
        c.color = Color(0.2+float(i)/16.0,0.7,1.0)
        c.position = Vector2(20+i*45, 250)
        c.size = Vector2(30, 10)
        add_child(c)
        bars.append(c)

func _process(delta):
    _fill_buffer()
    for i in range(bars.size()):
        var h = 20 + abs(sin(Time.get_ticks_msec()/300.0 + i))*120*volume
        bars[i].size.y = h
        bars[i].position.y = 500 - h

func _input(event):
    if event is InputEventKey and event.pressed:
        match event.keycode:
            KEY_A: freq = 261.63
            KEY_S: freq = 293.66
            KEY_D: freq = 329.63
            KEY_F: freq = 349.23
            KEY_G: freq = 392.00
            KEY_H: freq = 440.00
            KEY_J: freq = 493.88
            KEY_UP: volume = min(volume + 0.1,1.0)
            KEY_DOWN: volume = max(volume - 0.1,0.0)

func _fill_buffer():
    var frames = playback.get_frames_available()
    for i in range(frames):
        var sample = sin(phase * TAU) * volume
        phase = fmod(phase + freq / sample_hz, 1.0)
        playback.push_frame(Vector2(sample, sample))
