extends Node2D
@onready var anim = $AnimationPlayer
@onready var anim_blink = $AnimationPlayerBlink
var server = WebSocketMultiplayerPeer.new()
var queue: Array = []
var playing_queue := false

func _ready() -> void:
	server.create_server(9080)
	auto_blink()

func _process(_delta: float) -> void:
	server.poll()
	while server.get_available_packet_count() > 0:
		var msg = server.get_packet().get_string_from_utf8()
		var new_actions = Array(msg.split(","))
		queue.append_array(new_actions)
		if not playing_queue:
			play_queue()

func play_queue() -> void:
	playing_queue = true
	while queue.size() > 0:
		var action = queue.pop_front()

		if action == "smile":
			anim.stop()
			anim.speed_scale = 0.4
			anim.play(action)
			await anim.animation_finished
			anim.speed_scale = 1.0

		elif action == "talking":
			anim.stop()
			var repeats = 3
			for i in repeats:
				anim.play(action)
				await anim.animation_finished
					
		await get_tree().create_timer(0.3).timeout

	playing_queue = false

func auto_blink() -> void:
	await get_tree().create_timer(randf_range(2.0, 5.0)).timeout
	anim_blink.play("blink")
	await anim_blink.animation_finished
	auto_blink()
