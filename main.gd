extends Node2D

const LANES = [660.0, 860.0, 1060.0, 1260.0]
const CAR_Y = 880.0

var lane = 1
var car_x = 860.0
var speed = 600.0
var score = 0.0
var coins = 0
var scroll = 0.0
var timer = 0.0
var items = []
var state = "start"

func reset():
	lane = 1
	car_x = LANES[1]
	speed = 600.0
	score = 0.0
	coins = 0
	timer = 0.0
	items.clear()
	state = "play"

func _unhandled_input(event):
	var ok = event.is_action_pressed("ui_accept")
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A:
		ok = true
	if state != "play":
		if ok:
			reset()
		return
	if event.is_action_pressed("ui_left"):
		lane = max(lane - 1, 0)
	if event.is_action_pressed("ui_right"):
		lane = min(lane + 1, 3)

func _process(delta):
	if state == "play":
		speed = min(speed + 12.0 * delta, 1400.0)
		scroll = fmod(scroll + speed * delta, 160.0)
		score += speed * delta / 100.0
		car_x = move_toward(car_x, LANES[lane], 1500.0 * delta)
		timer -= delta
		if timer <= 0.0:
			spawn()
			timer = 420.0 / speed
		var me = Rect2(car_x - 55, CAR_Y - 100, 110, 200)
		for item in items.duplicate():
			item.y += speed * delta
			var size = Vector2(60, 60) if item.coin else Vector2(110, 200)
			if me.intersects(Rect2(Vector2(item.x, item.y) - size / 2, size)):
				if item.coin:
					coins += 1
					items.erase(item)
				else:
					state = "over"
			elif item.y > 1250.0:
				items.erase(item)
	queue_redraw()

func spawn():
	var colors = [Color("1e88e5"), Color("fdd835"), Color("8e24aa"), Color("43a047")]
	items.append({"x": LANES[randi() % 4], "y": -150.0, "coin": randf() < 0.3, "color": colors.pick_random()})

func draw_car(x, y, color):
	draw_rect(Rect2(x - 45, y - 90, 110, 200), Color(0, 0, 0, 0.3))
	for dx in [-65, 40]:
		for dy in [-75, 40]:
			draw_rect(Rect2(x + dx, y + dy, 25, 50), Color("111111"))
	var body = StyleBoxFlat.new()
	body.bg_color = color
	body.set_corner_radius_all(35)
	draw_style_box(body, Rect2(x - 55, y - 100, 110, 200))
	draw_rect(Rect2(x - 40, y - 45, 80, 45), Color("b3e5fc"))
	draw_rect(Rect2(x - 40, y + 45, 80, 25), Color("37474f"))
	draw_circle(Vector2(x - 30, y - 82), 10, Color("fff59d"))
	draw_circle(Vector2(x + 30, y - 82), 10, Color("fff59d"))

func text(s, y, size, x = 0.0, width = 1920.0):
	var font = ThemeDB.fallback_font
	draw_string_outline(font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER, width, size, 12, Color.BLACK)
	draw_string(font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER, width, size, Color.WHITE)

func _draw():
	draw_rect(Rect2(0, 0, 1920, 1080), Color("2e7d32"))
	draw_rect(Rect2(540, 0, 840, 1080), Color("424242"))
	for i in range(-1, 8):
		var y = i * 160.0 + scroll
		draw_rect(Rect2(540, y, 20, 80), Color("e53935"))
		draw_rect(Rect2(1360, y, 20, 80), Color("e53935"))
		for x in [755, 955, 1155]:
			draw_rect(Rect2(x, y, 10, 90), Color.WHITE)
		for x in [250, 1670]:
			if i % 2 == 0:
				draw_circle(Vector2(x, y), 70, Color("1b5e20"))
				draw_circle(Vector2(x - 20, y - 20), 40, Color("43a047"))
	for item in items:
		if item.coin:
			draw_circle(Vector2(item.x, item.y), 34, Color("ffb300"))
			draw_circle(Vector2(item.x, item.y), 22, Color("ffe082"))
		else:
			draw_car(item.x, item.y, item.color)
	draw_car(car_x, CAR_Y, Color("e53935"))
	text("Score: %d" % score, 80, 52, 0, 520)
	text("Coins: %d" % coins, 160, 52, 0, 520)
	if state == "start":
		text("HIGHWAY RACER", 450, 120)
		text("OK / A button dabayein", 600, 56)
	elif state == "over":
		text("GAME OVER", 450, 120)
		text("Score %d  |  Coins %d" % [score, coins], 580, 60)
		text("Dobara khelne ke liye OK dabayein", 700, 48)
