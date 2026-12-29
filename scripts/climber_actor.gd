extends Control

var climbing: bool = false
var animation_time: float = 0.0
var hit_recoil: float = 0.0
var climb_progress_driven: bool = false
var grip_settle: float = 0.0
var weight_transfer: float = 0.0
var boot_drive: float = 0.0
var grip_lock: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)
	queue_redraw()

func set_climbing(value: bool) -> void:
	if climbing == value:
		return
	climbing = value
	if not value:
		climb_progress_driven = false
		weight_transfer = 0.0
		boot_drive = 0.0
		grip_lock = 0.0
	queue_redraw()

func play_hit_reaction() -> void:
	hit_recoil = 1.0
	queue_redraw()

func play_grip_settle() -> void:
	# Brief boot impact and loose grit when the climber loads a new hold.
	grip_settle = 1.0
	queue_redraw()

func _process(delta: float) -> void:
	# Ana hareket eğrisi pozu sürmüyorsa karakterin kol-bacak animasyonu akmaya devam eder.
	if not climb_progress_driven:
		animation_time += delta * (1.2 if not climbing else 2.4)
	hit_recoil = maxf(0.0, hit_recoil - delta * 2.8)
	grip_settle = maxf(0.0, grip_settle - delta * 3.2)
	rotation = sin(animation_time * 7.0) * hit_recoil * 0.08
	queue_redraw()

func set_climb_progress(progress: float) -> void:
	climb_progress_driven = true
	var step: float = clampf(progress, 0.0, 1.0)
	var transfer_phase: float = step * TAU
	animation_time = step * TAU * 1.5
	# Y75: hands secure the next hold before the opposite boot drives the body upward.
	weight_transfer = sin(transfer_phase)
	boot_drive = pow(absf(sin(transfer_phase)), 1.4)
	grip_lock = 1.0 - absf(sin(transfer_phase))
	queue_redraw()

func _draw() -> void:
	var s: float = clampf(minf(size.x / 38.0, size.y / 49.0), 0.96, 2.72)
	# Y84: larger silhouette scale lets the climber read as the scene's main character.
	var center := Vector2(size.x * 0.5, size.y * 0.57)
	center.x -= sin(animation_time * 7.0) * hit_recoil * 2.8
	center.y += hit_recoil * 2.4
	var motion_strength: float = 1.0 if climbing else 0.46
	var climb_phase: float = sin(animation_time)
	# Her adimda bir el yukari uzanirken digeri kaya tutusunu korur.
	# Hareket genligi artirilir; mantiksal hedef ve oyuncu konumu degismez.
	var left_reach: float = pow(maxf(0.0, climb_phase), 0.68) * 24.0 * motion_strength * s
	var right_reach: float = pow(maxf(0.0, -climb_phase), 0.68) * 24.0 * motion_strength * s
	var reach: float = climb_phase * 6.0 * motion_strength * s
	var pull_phase: float = pow(maxf(0.0, sin(animation_time * 0.5 + 0.35)), 1.35)
	var body_pull: float = pull_phase * (9.0 if climbing else 0.35) * s
	# Tutunma aninda iki el de kayaya yuklenir; dirsekler ve eldivenler birlikte yukari cekilir.
	var grip_tension: float = (pull_phase * 1.5 + grip_lock * 1.2) * (1.0 if climbing else 0.0) * s
	var leg_swing: float = sin(animation_time + PI * 0.65) * (9.0 if climbing else 2.5) * s
	var body_bob: float = sin(animation_time * 2.0) * (1.8 if climbing else 1.05) * s
	var body_sway: float = sin(animation_time * 0.5) * (3.2 if climbing else 1.1) * s
	var wind_lean: float = sin(animation_time * 0.38 + 0.9) * (1.5 if climbing else 0.7) * s
	center.x += body_sway + wind_lean + weight_transfer * 2.2 * s
	center.y += boot_drive * 1.6 * s - grip_lock * 0.8 * s
	# Uzanilan kolun tersine hafif agirlik aktarimi: dagci tutunurken govdesini dengeler.
	center.x += (right_reach - left_reach) * 0.075
	center.y += body_bob - body_pull
	# On landing, knees and torso absorb the impact before settling back upright.
	var landing_compression: float = sin((1.0 - grip_settle) * PI) * grip_settle * 2.8 * s
	center.y += landing_compression
	# Strong contact shadow and a small ledge under the boots.
	draw_ellipse(center + Vector2(0, 18.0) * s, Vector2(17.0, 4.0) * s, Color(0.015, 0.025, 0.035, 0.34))
	draw_line(center + Vector2(-14, 16) * s, center + Vector2(14, 16) * s, Color("#252c32"), 3.0 * s, true)
	# A real safety tether leaves the harness and clips into a wall anchor.
	# It is scenery only and never affects the climbing route or input targets.
	var tether_harness := center + Vector2(1.0, 5.0) * s
	# Y79: the belay line responds to wind and load instead of staying perfectly rigid.
	var tether_tension: float = clampf(grip_lock * 0.62 + absf(weight_transfer) * 0.38, 0.0, 1.0) if climbing else 0.24
	var tether_sag: float = lerpf(5.0, 1.2, tether_tension)
	var tether_mid := center + Vector2(15.0 + wind_lean * 0.72 + weight_transfer * 1.2, -9.0 + tether_sag) * s
	var tether_anchor := center + Vector2(21.0 + wind_lean * 0.42, -27.0 + tether_sag * 0.18) * s
	draw_line(tether_harness, tether_mid, Color("#111a20", 0.92), 3.2 * s, true)
	draw_line(tether_mid, tether_anchor, Color("#111a20", 0.92), 3.2 * s, true)
	draw_line(tether_harness, tether_mid, Color("#d9c49f", 0.96), 1.25 * s, true)
	draw_line(tether_mid, tether_anchor, Color("#d9c49f", 0.96), 1.25 * s, true)
	# A short tension glint follows the loaded section of the belay line.
	var tether_glint := tether_mid.lerp(tether_anchor, 0.58)
	draw_line(tether_glint + Vector2(-1.2, -0.8) * s, tether_glint + Vector2(1.2, 0.8) * s, Color(0.94, 0.86, 0.68, 0.22 + tether_tension * 0.42), 1.1 * s, true)
	var tether_plate := PackedVector2Array([
		tether_anchor + Vector2(-4.0, -2.0) * s,
		tether_anchor + Vector2(3.0, -3.0) * s,
		tether_anchor + Vector2(5.0, 2.0) * s,
		tether_anchor + Vector2(-2.0, 4.0) * s
	])
	draw_colored_polygon(tether_plate, Color("#26343b", 0.96))
	draw_arc(tether_anchor, 2.8 * s, 0.0, TAU, 14, Color("#dce5e8"), 1.25 * s, true)
	draw_circle(tether_anchor, 0.9 * s, Color("#e5c27d"))
	# The detailed harness rope below carries the wind response.
	# Backpack with straps and side pocket.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-8, -9) * s, center + Vector2(-15, -6) * s,
		center + Vector2(-16, 5) * s, center + Vector2(-10, 10) * s,
		center + Vector2(-5, 4) * s, center + Vector2(-4, -6) * s
	]), Color("#233943"))
	draw_line(center + Vector2(-13, -3) * s, center + Vector2(-8, 5) * s, Color("#a9b5b8"), 1.2 * s, true)
	draw_circle(center + Vector2(-13, 4) * s, 2.0 * s, Color("#b94b53"))
	# Sirt cantasina sabitlenmis buz kazmasi: metal baslik, govde ve kavrama bandi.
	draw_line(center + Vector2(-14, 7) * s, center + Vector2(-7, -13) * s, Color("#111a20"), 3.0 * s, true)
	draw_line(center + Vector2(-14, 7) * s, center + Vector2(-7, -13) * s, Color("#9aa8b0"), 1.35 * s, true)
	draw_line(center + Vector2(-7, -13) * s, center + Vector2(-12, -16) * s, Color("#aeb9bf"), 2.0 * s, true)
	draw_line(center + Vector2(-12, -16) * s, center + Vector2(-17, -14) * s, Color("#aeb9bf"), 1.7 * s, true)
	draw_line(center + Vector2(-11, -2) * s, center + Vector2(-9, -6) * s, Color("#a83f4c"), 2.1 * s, true)
	draw_arc(center + Vector2(-14, 7) * s, 2.2 * s, 0.0, TAU, 12, Color("#d6c49d"), 1.0 * s)
	# Cantanin ust cebindeki kapak ve sikistirma tokalari.
	draw_line(center + Vector2(-14, -6) * s, center + Vector2(-7, -8) * s, Color("#82939c"), 1.0 * s, true)
	draw_rect(Rect2(center + Vector2(-12, -5) * s, Vector2(2.0, 1.6) * s), Color("#d7c39d"))
	# Legs bend at the knees; boots search for a foothold.
	var hip_left := center + Vector2(-3, 5) * s
	var hip_right := center + Vector2(3, 5) * s
	var lift_left: float = maxf(0.0, sin(animation_time + PI * 0.65)) * (14.0 if climbing else 0.4) + boot_drive * 2.0
	var lift_right: float = maxf(0.0, -sin(animation_time + PI * 0.65)) * (13.0 if climbing else 0.4) + boot_drive * 1.2
	var knee_left := center + Vector2(-8 + leg_swing, 12 - lift_left - maxf(0.0, leg_swing) * 0.25 + landing_compression * 0.85) * s
	var knee_right := center + Vector2(8 - leg_swing, 10 - lift_right - maxf(0.0, -leg_swing) * 0.25 + landing_compression * 0.85) * s
	# Yukari basan bot, kaya tutusuna yaklasirken ayak bileginden hafif doner.
	var toe_roll_left: float = maxf(0.0, sin(animation_time + PI * 0.65)) * (1.8 if climbing else 0.0)
	var toe_roll_right: float = maxf(0.0, -sin(animation_time + PI * 0.65)) * (1.8 if climbing else 0.0)
	var boot_left := knee_left + Vector2(-3 - lift_left * 0.18 - toe_roll_left, 4 - lift_left * 0.72) * s
	var boot_right := knee_right + Vector2(4 + lift_right * 0.18 + toe_roll_right, 4 - lift_right * 0.72) * s
	# Two irregular foothold lips catch the boot toes and cast a short contact shadow.
	for boot_contact in [boot_left, boot_right]:
		var foot_center: Vector2 = boot_contact + Vector2(0.0, 4.0) * s
		var foot_shelf := PackedVector2Array([
			foot_center + Vector2(-7.0, 1.0) * s,
			foot_center + Vector2(-4.0, -2.0) * s,
			foot_center + Vector2(2.0, -2.5) * s,
			foot_center + Vector2(7.0, 0.5) * s,
			foot_center + Vector2(4.0, 3.0) * s,
			foot_center + Vector2(-5.0, 3.0) * s
		])
		draw_colored_polygon(foot_shelf, Color("#0d151c", 0.7))
		draw_colored_polygon(foot_shelf, Color("#46514e", 0.98))
		draw_line(foot_shelf[1], foot_shelf[2], Color("#b5b39c", 0.72), 1.0 * s, true)
		# Y76: the boot toe visibly presses into the ledge; the contact shadow tightens under load.
		var toe_pressure: float = clampf(boot_drive * 0.62 + grip_lock * 0.18, 0.0, 0.8) if climbing else 0.0
		draw_line(foot_center + Vector2(-4.5, -1.0) * s, foot_center + Vector2(4.5, -1.0) * s, Color(0.035, 0.055, 0.06, toe_pressure), 2.2 * s, true)
		draw_line(foot_center + Vector2(-3.0, -2.7) * s, foot_center + Vector2(2.5, -2.7) * s, Color(0.78, 0.77, 0.68, toe_pressure * 0.75), 0.9 * s, true)
	# Kalin, eklemli dagci pantolonu: uyluk ve baldirlar ayri hacimlerle cizilir.
	draw_colored_polygon(PackedVector2Array([
		hip_left + Vector2(-2.8, -1.0) * s,
		hip_left + Vector2(2.8, -1.0) * s,
		knee_left + Vector2(3.0, 1.0) * s,
		knee_left + Vector2(-2.6, 1.8) * s
	]), Color("#26313a"))
	draw_colored_polygon(PackedVector2Array([
		hip_right + Vector2(-2.8, -1.0) * s,
		hip_right + Vector2(2.8, -1.0) * s,
		knee_right + Vector2(2.6, 1.8) * s,
		knee_right + Vector2(-3.0, 1.0) * s
	]), Color("#26313a"))
	draw_colored_polygon(PackedVector2Array([
		knee_left + Vector2(-2.4, -0.5) * s,
		knee_left + Vector2(2.5, -0.5) * s,
		boot_left + Vector2(2.2, 1.0) * s,
		boot_left + Vector2(-2.2, 1.0) * s
	]), Color("#343e47"))
	draw_colored_polygon(PackedVector2Array([
		knee_right + Vector2(-2.5, -0.5) * s,
		knee_right + Vector2(2.4, -0.5) * s,
		boot_right + Vector2(2.2, 1.0) * s,
		boot_right + Vector2(-2.2, 1.0) * s
	]), Color("#343e47"))
	# Dikis ve yan paneller bacaklarin bukulme hareketini belirginlestirir.
	draw_line(hip_left + Vector2(-1.8, 0.0) * s, knee_left + Vector2(-1.8, 0.0) * s, Color("#87939a"), 0.8 * s, true)
	draw_line(hip_right + Vector2(1.8, 0.0) * s, knee_right + Vector2(1.8, 0.0) * s, Color("#87939a"), 0.8 * s, true)
	draw_line(knee_left + Vector2(-1.4, 1.0) * s, boot_left + Vector2(-1.2, 0.5) * s, Color("#111a22"), 0.9 * s, true)
	draw_line(knee_right + Vector2(1.4, 1.0) * s, boot_right + Vector2(1.2, 0.5) * s, Color("#111a22"), 0.9 * s, true)
	# Kayaya surtunmeye karsi dizlikler; diz eklemiyle birlikte hareket eder.
	var knee_pad_left := knee_left + Vector2(0.0, 0.4) * s
	var knee_pad_right := knee_right + Vector2(0.0, 0.4) * s
	draw_colored_polygon(PackedVector2Array([
		knee_pad_left + Vector2(-2.8, -2.0) * s,
		knee_pad_left + Vector2(1.8, -2.4) * s,
		knee_pad_left + Vector2(3.0, 0.8) * s,
		knee_pad_left + Vector2(1.2, 2.6) * s,
		knee_pad_left + Vector2(-2.4, 1.8) * s
	]), Color("#303a43"))
	draw_colored_polygon(PackedVector2Array([
		knee_pad_right + Vector2(-1.8, -2.4) * s,
		knee_pad_right + Vector2(2.8, -2.0) * s,
		knee_pad_right + Vector2(2.4, 1.8) * s,
		knee_pad_right + Vector2(-1.2, 2.6) * s,
		knee_pad_right + Vector2(-3.0, 0.8) * s
	]), Color("#303a43"))
	draw_line(knee_pad_left + Vector2(-1.8, -1.2) * s, knee_pad_left + Vector2(1.5, -1.4) * s, Color("#89959c"), 0.9 * s, true)
	draw_line(knee_pad_right + Vector2(-1.5, -1.4) * s, knee_pad_right + Vector2(1.8, -1.2) * s, Color("#89959c"), 0.9 * s, true)
	draw_line(knee_pad_left + Vector2(-2.2, 2.0) * s, knee_pad_left + Vector2(2.0, 2.2) * s, Color("#171f26"), 0.9 * s, true)
	draw_line(knee_pad_right + Vector2(-2.0, 2.2) * s, knee_pad_right + Vector2(2.2, 2.0) * s, Color("#171f26"), 0.9 * s, true)
	draw_line(boot_left, boot_left + Vector2(-4, 0.8 - lift_left * 0.12) * s, Color("#11191f"), 3.2 * s, true)
	draw_line(boot_right, boot_right + Vector2(4, 0.8 - lift_right * 0.12) * s, Color("#11191f"), 3.2 * s, true)
	# Reinforced mountaineering parka: broad shoulders, shaped waist and layered panels.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-9, -12) * s, center + Vector2(-5, -15) * s,
		center + Vector2(5, -15) * s, center + Vector2(9, -11) * s,
		center + Vector2(10, 2) * s, center + Vector2(6, 8) * s,
		center + Vector2(-6, 8) * s, center + Vector2(-10, 2) * s
	]), Color("#202a32"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-8, -12) * s, center + Vector2(-4, -14) * s,
		center + Vector2(5, -14) * s, center + Vector2(8, -10) * s,
		center + Vector2(8, 2) * s, center + Vector2(4, 7) * s,
		center + Vector2(-6, 6) * s, center + Vector2(-9, 1) * s
	]), Color("#a83f4c"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-8, -11) * s, center + Vector2(-3, -13) * s,
		center + Vector2(-1, 5) * s, center + Vector2(-7, 5) * s
	]), Color("#d45c64"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-4, -14) * s, center + Vector2(0, -9) * s,
		center + Vector2(4, -14) * s, center + Vector2(2, -16) * s
	]), Color("#762f3a"))
	draw_line(center + Vector2(-7, 6) * s, center + Vector2(6, 6) * s, Color("#252d35"), 2.0 * s, true)
	draw_line(center + Vector2(-6, 1) * s, center + Vector2(6, 1) * s, Color("#d9c5a8"), 2.0 * s, true)
	draw_line(center + Vector2(-5, -4) * s, center + Vector2(5, 4) * s, Color("#f0d9c9"), 1.2 * s, true)
	draw_line(center + Vector2(5, -4) * s, center + Vector2(-5, 4) * s, Color("#f0d9c9"), 1.2 * s, true)
	# Fermuar, gogus cebi ve mont dikişleri.
	draw_line(center + Vector2(0, -10) * s, center + Vector2(0, 5) * s, Color("#303941"), 1.0 * s, true)
	draw_circle(center + Vector2(0, -3) * s, 0.8 * s, Color("#d9c5a8"))
	draw_rect(Rect2(center + Vector2(3.0, -8.0) * s, Vector2(3.8, 4.2) * s), Color("#87343e"))
	draw_line(center + Vector2(3.0, -8.0) * s, center + Vector2(6.8, -8.0) * s, Color("#e0a2a0"), 0.8 * s, true)

	# Y70: a clearly readable climbing harness sits over the parka and joins
	# the safety system with a belay loop, leg loops and clipped hardware.
	var harness_belt := PackedVector2Array([
		center + Vector2(-9.0, 3.0) * s, center + Vector2(-7.0, 1.0) * s,
		center + Vector2(7.0, 1.0) * s, center + Vector2(9.0, 3.0) * s,
		center + Vector2(7.0, 6.0) * s, center + Vector2(-7.0, 6.0) * s
	])
	draw_colored_polygon(harness_belt, Color("#202b32"))
	draw_polyline(PackedVector2Array([
		harness_belt[0], harness_belt[1], harness_belt[2], harness_belt[3]
	]), Color("#d7c49c"), 1.25 * s, true)
	draw_line(center + Vector2(-7.0, 5.0) * s, center + Vector2(7.0, 5.0) * s, Color("#c5a96f"), 1.4 * s, true)
	draw_rect(Rect2(center + Vector2(-2.0, 2.0) * s, Vector2(4.0, 3.2) * s), Color("#8c9ba0"))
	draw_rect(Rect2(center + Vector2(-1.0, 2.6) * s, Vector2(2.0, 2.0) * s), Color("#29343b"))
	# Two padded leg loops follow the hips and remain visible during the kick.
	draw_arc(center + Vector2(-4.0, 9.0) * s, 5.0 * s, 0.12, PI - 0.12, 18, Color("#d2bd91"), 2.0 * s, true)
	draw_arc(center + Vector2(4.0, 9.0) * s, 5.0 * s, 0.12, PI - 0.12, 18, Color("#d2bd91"), 2.0 * s, true)
	draw_line(center + Vector2(-8.0, 5.0) * s, center + Vector2(-7.0, 9.0) * s, Color("#27333a"), 2.0 * s, true)
	draw_line(center + Vector2(8.0, 5.0) * s, center + Vector2(7.0, 9.0) * s, Color("#27333a"), 2.0 * s, true)
	# Belay loop and two clipped carabiners add a visible connection point.
	draw_line(center + Vector2(0.0, 5.0) * s, center + Vector2(0.0, 11.0) * s, Color("#d9c49a"), 2.0 * s, true)
	draw_arc(center + Vector2(0.0, 12.0) * s, 3.2 * s, 0.0, TAU, 16, Color("#c6d2d5"), 1.35 * s, true)
	for clip_offset in [Vector2(-7.0, 3.0), Vector2(7.0, 3.0)]:
		var clip_center: Vector2 = center + clip_offset * s
		draw_arc(clip_center, 2.7 * s, 0.0, TAU, 14, Color("#d8c18e"), 1.2 * s, true)
		draw_line(clip_center + Vector2(-1.4, -2.0) * s, clip_center + Vector2(1.6, 2.0) * s, Color("#34434a"), 0.9 * s, true)

	# Arms alternate between a high rock grip and a lower balance hold.
	# Omuz kusagi yukari cekiste gerilir; govdeyi kollarin kuvvetine baglar.
	var shoulder_lift: float = grip_tension * 0.32
	var shoulder_left := center + Vector2(-6, -9 - shoulder_lift) * s
	var shoulder_right := center + Vector2(6, -9 - shoulder_lift) * s
	var elbow_left := center + Vector2(-12 - left_reach * 0.28, -14 - left_reach * 0.48 - grip_tension * 0.45) * s
	var hand_left := center + Vector2(-15 - left_reach * 0.45, -24 - left_reach - grip_tension) * s
	var elbow_right := center + Vector2(12 + right_reach * 0.28, -3 - right_reach * 0.48 - grip_tension * 0.45) * s
	var hand_right := center + Vector2(17 + right_reach * 0.45, -9 - right_reach - grip_tension) * s
	# Small fractured handholds sit directly behind the gloves, so the climber
	# visibly loads the rock instead of floating in front of the wall.
	for grip_point in [hand_left, hand_right]:
		var grip_center: Vector2 = grip_point + Vector2(0.0, 3.0) * s
		var grip_shape := PackedVector2Array([
			grip_center + Vector2(-7.0, 1.0) * s,
			grip_center + Vector2(-4.0, -3.0) * s,
			grip_center + Vector2(3.0, -4.0) * s,
			grip_center + Vector2(8.0, 0.0) * s,
			grip_center + Vector2(4.0, 4.0) * s,
			grip_center + Vector2(-5.0, 4.0) * s
		])
		draw_colored_polygon(grip_shape, Color("#101820", 0.72))
		draw_colored_polygon(grip_shape, Color("#59635f", 0.96))
		draw_polyline(PackedVector2Array([grip_shape[1], grip_shape[2], grip_shape[3]]), Color("#b5b6a2", 0.78), 1.0 * s, true)
		draw_line(grip_center + Vector2(-2.0, 1.0) * s, grip_center + Vector2(2.0, 3.0) * s, Color("#273139", 0.9), 1.0 * s, true)
		# Y76: a compressed contact crescent and tiny chalk flecks show the glove loading the hold.
		var palm_pressure: float = grip_lock * (0.45 if climbing else 0.0)
		draw_arc(grip_center + Vector2(0.0, 1.0) * s, 7.2 * s, PI * 0.12, PI * 0.88, 14, Color(0.08, 0.12, 0.13, palm_pressure), 1.8 * s, true)
		draw_line(grip_center + Vector2(-4.0, 4.0) * s, grip_center + Vector2(3.0, 5.0) * s, Color(0.78, 0.76, 0.66, palm_pressure), 1.0 * s, true)
		for chalk_index in range(2):
			var chalk_offset := Vector2(-5.0 + float(chalk_index) * 10.0, -5.0 - boot_drive * 1.5) * s
			draw_circle(grip_center + chalk_offset, 0.65 * s, Color(0.82, 0.81, 0.72, palm_pressure * 0.8))
	# Thick insulated sleeves have dark seams and red fabric highlights.
	draw_line(shoulder_left, elbow_left, Color("#202a32"), 7.0 * s, true)
	draw_line(elbow_left, hand_left, Color("#202a32"), 6.0 * s, true)
	draw_line(shoulder_right, elbow_right, Color("#202a32"), 7.0 * s, true)
	draw_line(elbow_right, hand_right, Color("#202a32"), 6.0 * s, true)
	draw_line(shoulder_left, elbow_left, Color("#a83f4c"), 5.2 * s, true)
	draw_line(elbow_left, hand_left, Color("#b94b55"), 4.0 * s, true)
	draw_line(shoulder_right, elbow_right, Color("#a83f4c"), 5.2 * s, true)
	draw_line(elbow_right, hand_right, Color("#b94b55"), 4.0 * s, true)
	draw_line(shoulder_left + Vector2(0, 1) * s, elbow_left + Vector2(0, 1) * s, Color("#e07a7d"), 1.0 * s, true)
	draw_line(shoulder_right + Vector2(0, 1) * s, elbow_right + Vector2(0, 1) * s, Color("#e07a7d"), 1.0 * s, true)

	# Y72: high-visibility reflective safety bands catch the light on sleeves,
	# pack and lower legs, making the climber easier to read against dark rock.
	var reflective := Color("#e8c77d", 0.92)
	draw_line(shoulder_left.lerp(elbow_left, 0.78) + Vector2(-1.2, -1.0) * s, shoulder_left.lerp(elbow_left, 0.78) + Vector2(1.2, 1.0) * s, reflective, 2.0 * s, true)
	draw_line(shoulder_right.lerp(elbow_right, 0.78) + Vector2(-1.2, -1.0) * s, shoulder_right.lerp(elbow_right, 0.78) + Vector2(1.2, 1.0) * s, reflective, 2.0 * s, true)
	draw_line(knee_left.lerp(boot_left, 0.72) + Vector2(-2.2, 0.0) * s, knee_left.lerp(boot_left, 0.72) + Vector2(2.2, 0.0) * s, reflective, 1.5 * s, true)
	draw_line(knee_right.lerp(boot_right, 0.72) + Vector2(-2.2, 0.0) * s, knee_right.lerp(boot_right, 0.72) + Vector2(2.2, 0.0) * s, reflective, 1.5 * s, true)
	var pack_reflector := PackedVector2Array([
		center + Vector2(-15.0, -5.0) * s, center + Vector2(-10.0, -7.0) * s,
		center + Vector2(-9.0, -4.0) * s, center + Vector2(-14.0, -2.0) * s
	])
	draw_colored_polygon(pack_reflector, Color("#e8c77d", 0.88))
	draw_line(center + Vector2(-8.0, -10.0) * s, center + Vector2(7.0, -10.0) * s, Color("#e8c77d", 0.72), 1.25 * s, true)

	# Dirsek korumalari, kol hareketiyle ayni eklem noktasinda kalir.
	draw_circle(elbow_left, 2.5 * s, Color("#303a43"))
	draw_arc(elbow_left, 2.2 * s, PI, TAU, 12, Color("#89959c"), 0.8 * s)
	draw_circle(elbow_right, 2.5 * s, Color("#303a43"))
	draw_arc(elbow_right, 2.2 * s, PI, TAU, 12, Color("#89959c"), 0.8 * s)
	draw_line(elbow_right, hand_right, Color("#dfb99e"), 3.0 * s, true)
	var grip_close: float = 0.5 + 0.5 * sin(animation_time * 1.8 + 0.7)
	var finger_tuck: float = (1.0 - grip_close) * 1.6 * s
	# Koyu dağcı eldivenleri: avuç, bilek manşeti ve kıvrılan parmaklar.
	var glove_color := Color("#252d35")
	var glove_edge := Color("#aeb8bf")
	var left_glove := PackedVector2Array([
		hand_left + Vector2(-2.8, -1.5) * s,
		hand_left + Vector2(1.8, -2.0) * s,
		hand_left + Vector2(3.0, 1.0) * s,
		hand_left + Vector2(1.0, 3.0) * s,
		hand_left + Vector2(-2.4, 2.2) * s
	])
	var right_glove := PackedVector2Array([
		hand_right + Vector2(-1.8, -2.0) * s,
		hand_right + Vector2(2.8, -1.5) * s,
		hand_right + Vector2(2.4, 2.2) * s,
		hand_right + Vector2(-1.0, 3.0) * s,
		hand_right + Vector2(-3.0, 1.0) * s
	])
	draw_colored_polygon(left_glove, glove_color)
	draw_colored_polygon(right_glove, glove_color)
	draw_line(hand_left + Vector2(-1.0, 0.8) * s, hand_left + Vector2(-3.0, 2.2 + finger_tuck) * s, glove_edge, 1.0 * s, true)
	draw_line(hand_left + Vector2(0.0, 1.2) * s, hand_left + Vector2(-1.0, 3.0 + finger_tuck) * s, glove_edge, 1.0 * s, true)
	draw_line(hand_left + Vector2(1.0, 0.5) * s, hand_left + Vector2(1.8, 2.4 + finger_tuck) * s, glove_edge, 0.9 * s, true)
	draw_line(hand_right + Vector2(1.0, 0.8) * s, hand_right + Vector2(3.0, 2.2 + finger_tuck) * s, glove_edge, 1.0 * s, true)
	draw_line(hand_right + Vector2(0.0, 1.2) * s, hand_right + Vector2(1.0, 3.0 + finger_tuck) * s, glove_edge, 1.0 * s, true)
	draw_line(hand_right + Vector2(-1.0, 0.5) * s, hand_right + Vector2(-1.8, 2.4 + finger_tuck) * s, glove_edge, 0.9 * s, true)
	draw_line(hand_left + Vector2(-1.5, -2.0) * s, hand_left + Vector2(1.5, -2.0) * s, Color("#c5cdd2"), 1.0 * s, true)
	draw_line(hand_right + Vector2(-1.5, -2.0) * s, hand_right + Vector2(1.5, -2.0) * s, Color("#c5cdd2"), 1.0 * s, true)
	# Kapusonun golgesi ve kalin boyunluk, bas ile mont arasindaki gecisi belirginlestirir.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-7.5, -22.0) * s, center + Vector2(-8.5, -16.0) * s,
		center + Vector2(-6.0, -11.5) * s, center + Vector2(6.0, -11.5) * s,
		center + Vector2(8.5, -16.0) * s, center + Vector2(7.5, -22.0) * s,
		center + Vector2(3.0, -27.0) * s, center + Vector2(-3.0, -27.0) * s
	]), Color("#18242d"))
	draw_arc(center + Vector2(0.0, -19.0) * s, 8.0 * s, PI * 1.08, PI * 1.92, 18, Color("#697983"), 1.25 * s, true)
	draw_line(center + Vector2(-5.0, -13.5) * s, center + Vector2(5.0, -13.5) * s, Color("#d17b7e"), 1.4 * s, true)
	# Face, helmet shell, rim and headlamp.
	draw_circle(center + Vector2(0, -20) * s, 5.2 * s, Color("#d9ad91"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-6, -21) * s, center + Vector2(-4, -27) * s,
		center + Vector2(2, -29) * s, center + Vector2(7, -25) * s,
		center + Vector2(6, -21) * s
	]), Color("#c7d0d6"))
	draw_line(center + Vector2(-7, -21) * s, center + Vector2(7, -21) * s, Color("#e8edf0"), 2.0 * s, true)
	# Helmet visor, side vents and a clear headlamp mount.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-5, -23) * s, center + Vector2(4, -24) * s,
		center + Vector2(6, -21) * s, center + Vector2(-4, -20) * s
	]), Color("#52616c"))
	draw_line(center + Vector2(-4, -22) * s, center + Vector2(4, -22) * s, Color("#dce4e9"), 0.8 * s, true)
	draw_line(center + Vector2(-4, -26) * s, center + Vector2(-2, -27) * s, Color("#657580"), 0.8 * s, true)
	draw_line(center + Vector2(1, -27) * s, center + Vector2(3, -26) * s, Color("#657580"), 0.8 * s, true)
	# Kaskin cene kayisi ve yan baglanti noktasi.
	draw_line(center + Vector2(-5, -20) * s, center + Vector2(-2, -15) * s, Color("#343d45"), 1.2 * s, true)
	draw_line(center + Vector2(-2, -15) * s, center + Vector2(4, -16) * s, Color("#343d45"), 1.2 * s, true)
	draw_circle(center + Vector2(-5, -20) * s, 0.9 * s, Color("#aeb8bf"))
	draw_circle(center + Vector2(2, -26) * s, 1.4 * s, Color("#f5d98a"))
	# Kask feneri, bakis yonunde yumusak ve nabiz gibi degisen bir isik hüzmesi yayar.
	var lamp_origin := center + Vector2(2, -26) * s
	var lamp_pulse: float = 0.5 + 0.5 * sin(animation_time * 2.6)
	var lamp_reach: float = (27.0 + lamp_pulse * 5.0) * s
	var lamp_spread: float = (10.0 + lamp_pulse * 2.0) * s
	# Y78: layered headlamp cone and a soft rock-face hotspot make the climber's
	# light read as a beam with a landing point, not a flat triangular decal.
	var beam_end := lamp_origin + Vector2(lamp_reach, -lamp_spread * 0.55)
	var beam_side := Vector2(-lamp_spread * 0.62, lamp_spread * 0.78)
	draw_colored_polygon(PackedVector2Array([
		lamp_origin + Vector2(1.0, -1.0) * s,
		beam_end + beam_side * 1.25,
		beam_end - beam_side * 0.85,
		lamp_origin + Vector2(2.0 * s, 2.0 * s)
	]), Color("#f8e6a8", 0.018 + lamp_pulse * 0.014))
	draw_colored_polygon(PackedVector2Array([
		lamp_origin + Vector2(1.0, -0.5) * s,
		beam_end + beam_side * 0.62,
		beam_end - beam_side * 0.42,
		lamp_origin + Vector2(1.5 * s, 1.5 * s)
	]), Color("#fff0bd", 0.025 + lamp_pulse * 0.022))
	draw_line(lamp_origin, beam_end, Color("#fff0bd", 0.14 + lamp_pulse * 0.10), 1.0 * s, true)
	draw_line(lamp_origin + Vector2(1.0, 1.0) * s, beam_end + beam_side * 0.28, Color("#fff5d2", 0.075 + lamp_pulse * 0.045), 0.8 * s, true)
	draw_circle(beam_end, (3.2 + lamp_pulse * 1.0) * s, Color("#f6e6b4", 0.035 + lamp_pulse * 0.025))
	draw_circle(beam_end, (1.6 + lamp_pulse * 0.45) * s, Color("#fff0c0", 0.12 + lamp_pulse * 0.08))
	draw_circle(lamp_origin, (1.4 + lamp_pulse * 0.45) * s, Color("#fff2bd", 0.92))
	# Snow goggles, padded ear cups and a warm neck gaiter give the climber a clearer alpine silhouette.
	draw_line(center + Vector2(-7, -23) * s, center + Vector2(7, -23) * s, Color("#202a32"), 2.0 * s, true)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-5.5, -24.0) * s, center + Vector2(-1.0, -24.0) * s,
		center + Vector2(-0.4, -20.8) * s, center + Vector2(-5.0, -20.4) * s
	]), Color("#263e4b"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(1.0, -24.0) * s, center + Vector2(5.5, -24.0) * s,
		center + Vector2(5.0, -20.4) * s, center + Vector2(0.4, -20.8) * s
	]), Color("#263e4b"))
	draw_line(center + Vector2(-4.8, -23.2) * s, center + Vector2(-1.5, -23.2) * s, Color("#a8d4df"), 0.8 * s, true)
	draw_line(center + Vector2(1.5, -23.2) * s, center + Vector2(4.8, -23.2) * s, Color("#a8d4df"), 0.8 * s, true)
	draw_line(center + Vector2(-6.0, -23.0) * s, center + Vector2(-8.0, -21.0) * s, Color("#343d45"), 1.0 * s, true)
	draw_line(center + Vector2(6.0, -23.0) * s, center + Vector2(8.0, -21.0) * s, Color("#343d45"), 1.0 * s, true)
	draw_circle(center + Vector2(-6.0, -19.0) * s, 1.5 * s, Color("#687984"))
	draw_circle(center + Vector2(6.0, -19.0) * s, 1.5 * s, Color("#687984"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-4.5, -16.0) * s, center + Vector2(4.5, -16.0) * s,
		center + Vector2(3.5, -12.5) * s, center + Vector2(-3.5, -12.5) * s
	]), Color("#7e3540"))
	draw_line(center + Vector2(-3.5, -14.0) * s, center + Vector2(3.5, -14.0) * s, Color("#d17b7e"), 0.9 * s, true)
	# Mont panelleri, dikiş hatları ve omuzlardaki kar tutunma izleri.
	var fabric_wave: float = sin(animation_time * 2.0 + 0.4) * 0.8 * s
	draw_line(center + Vector2(-7.0, -7.0) * s, center + Vector2(-3.0, 1.0 + fabric_wave) * s, Color("#f2a0a0", 0.42), 1.0 * s, true)
	draw_line(center + Vector2(7.0, -7.0) * s, center + Vector2(3.0, 1.0 - fabric_wave) * s, Color("#f2a0a0", 0.42), 1.0 * s, true)
	draw_line(center + Vector2(-5.0, 2.0) * s, center + Vector2(5.0, 2.0) * s, Color("#612b35", 0.78), 1.0 * s, true)
	draw_circle(center + Vector2(-9.0, -8.0) * s, 1.0 * s, Color("#f4c6aa", 0.7))
	draw_circle(center + Vector2(9.0, -8.0) * s, 1.0 * s, Color("#f4c6aa", 0.7))
	# Sirt cantasi kayislarindaki tokalar ve sallanan kucuk ekipman halkasi.
	var pack_bounce: float = sin(animation_time * 2.0 + 1.1) * 1.1 * s
	draw_line(center + Vector2(-12.0, -5.0) * s, center + Vector2(-9.0, 8.0 + pack_bounce) * s, Color("#d5c5a6", 0.88), 1.2 * s, true)
	draw_rect(Rect2(center + Vector2(-12.0, 0.0 + pack_bounce) * s, Vector2(3.0, 2.2) * s), Color("#d5c5a6"))
	draw_arc(center + Vector2(-15.0, 8.0 + pack_bounce) * s, 2.0 * s, 0.2, PI * 1.8, 12, Color("#e5c27d", 0.9), 1.0 * s, true)
	# Nefes, soguk havada kisa sure gorunen ve dagilan bir buhar bulutu.
	var breath_phase: float = fposmod(animation_time * 0.42, 1.0)
	var breath_alpha: float = (1.0 - breath_phase) * 0.20
	var breath_origin := center + Vector2(8.0, -23.0) * s
	for puff in range(3):
		var puff_progress: float = breath_phase + float(puff) * 0.12
		var puff_pos := breath_origin + Vector2(puff_progress * 13.0, -puff_progress * 8.0) * s
		draw_circle(puff_pos, (1.2 + puff_progress * 1.8) * s, Color("#dff4fb", breath_alpha * (1.0 - float(puff) * 0.18)))
	# Climbing gloves make each rock grip easier to read.
	draw_line(elbow_left, hand_left, Color("#b77c61"), 1.1 * s, true)
	draw_line(elbow_right, hand_right, Color("#b77c61"), 1.1 * s, true)
	draw_arc(hand_left, 2.5 * s, -0.9, 1.1, 12, Color("#f1d6bd"), 1.0 * s)
	draw_arc(hand_right, 2.5 * s, 2.0, 4.0, 12, Color("#f1d6bd"), 1.0 * s)
	# Reinforced boot toes and visible sole edges.
	draw_line(boot_left + Vector2(-1, 1.0) * s, boot_left + Vector2(-5.2, 1.8) * s, Color("#69737a"), 1.0 * s, true)
	draw_line(boot_right + Vector2(1, 1.0) * s, boot_right + Vector2(5.2, 1.8) * s, Color("#69737a"), 1.0 * s, true)
	# Kaya basan burun korumalari, kalin taban ve kucuk taban disleri.
	var left_toe := boot_left + Vector2(-2.8, 0.5 - lift_left * 0.12) * s
	var right_toe := boot_right + Vector2(2.8, 0.5 - lift_right * 0.12) * s
	draw_colored_polygon(PackedVector2Array([
		left_toe + Vector2(2.0, -2.0) * s,
		left_toe + Vector2(-2.8, -1.6) * s,
		left_toe + Vector2(-5.0, 0.2) * s,
		left_toe + Vector2(-3.2, 2.0) * s,
		left_toe + Vector2(2.2, 1.8) * s
	]), Color("#202a32"))
	draw_colored_polygon(PackedVector2Array([
		right_toe + Vector2(-2.0, -2.0) * s,
		right_toe + Vector2(2.8, -1.6) * s,
		right_toe + Vector2(5.0, 0.2) * s,
		right_toe + Vector2(3.2, 2.0) * s,
		right_toe + Vector2(-2.2, 1.8) * s
	]), Color("#202a32"))
	draw_line(left_toe + Vector2(-4.2, 1.8) * s, left_toe + Vector2(2.0, 2.0) * s, Color("#080e13"), 1.5 * s, true)
	draw_line(right_toe + Vector2(-2.0, 2.0) * s, right_toe + Vector2(4.2, 1.8) * s, Color("#080e13"), 1.5 * s, true)
	for tread in range(3):
		var tread_y: float = float(tread - 1) * 1.25
		draw_line(left_toe + Vector2(-3.0, tread_y) * s, left_toe + Vector2(-1.8, tread_y + 0.4) * s, Color("#87939a"), 0.65 * s, true)
		draw_line(right_toe + Vector2(3.0, tread_y) * s, right_toe + Vector2(1.8, tread_y + 0.4) * s, Color("#87939a"), 0.65 * s, true)
	# Metal crampon points beneath both boots catch the rock and ice visually.
	for tooth in range(3):
		var tooth_offset: float = float(tooth - 1) * 2.1
		draw_line(left_toe + Vector2(tooth_offset - 0.8, 1.6) * s, left_toe + Vector2(tooth_offset, 3.6) * s, Color("#c2cbd0"), 1.0 * s, true)
		draw_line(right_toe + Vector2(tooth_offset + 0.8, 1.6) * s, right_toe + Vector2(tooth_offset, 3.6) * s, Color("#c2cbd0"), 1.0 * s, true)
	draw_line(left_toe + Vector2(-4.0, 2.2) * s, left_toe + Vector2(4.0, 2.2) * s, Color("#d5a95f"), 0.8 * s, true)
	draw_line(right_toe + Vector2(-4.0, 2.2) * s, right_toe + Vector2(4.0, 2.2) * s, Color("#d5a95f"), 0.8 * s, true)
	# Climbing harness thigh loops and chest strap.
	draw_line(center + Vector2(-7, 5) * s, center + Vector2(-10, 10) * s, Color("#d9c5a8"), 1.5 * s, true)
	draw_line(center + Vector2(7, 5) * s, center + Vector2(10, 10) * s, Color("#d9c5a8"), 1.5 * s, true)
	draw_line(center + Vector2(-5, -5) * s, center + Vector2(5, -5) * s, Color("#e8c9a8"), 1.0 * s, true)
	# Compact chest-mounted climbing radio with antenna, speaker grille and status LED.
	var radio_center := center + Vector2(6.2, -1.5) * s
	draw_rect(Rect2(radio_center + Vector2(-2.8, -3.2) * s, Vector2(5.6, 7.0) * s), Color("#263b43"), true)
	draw_rect(Rect2(radio_center + Vector2(-2.1, -2.5) * s, Vector2(4.2, 5.6) * s), Color("#405963"), true)
	draw_line(radio_center + Vector2(1.0, -3.0) * s, radio_center + Vector2(2.1, -6.8) * s, Color("#c5d0d2"), 0.9 * s, true)
	for radio_line in range(3):
		var radio_y: float = float(radio_line - 1) * 1.35
		draw_line(radio_center + Vector2(-1.2, radio_y) * s, radio_center + Vector2(1.2, radio_y) * s, Color("#aabdc0"), 0.65 * s, true)
	draw_circle(radio_center + Vector2(1.4, -1.7) * s, 0.65 * s, Color("#a8e6a2"))
	# Small carabiner and harness buckle.
	draw_arc(center + Vector2(0, 4) * s, 3.2 * s, 0.0, TAU, 16, Color("#e5c27d"), 1.4 * s)
	# Harness gear cluster: chalk pouch, two locking carabiners and a short rope coil.
	var gear_anchor := center + Vector2(9.0, 8.0) * s
	draw_colored_polygon(PackedVector2Array([
		gear_anchor + Vector2(-2.8, -2.0) * s,
		gear_anchor + Vector2(2.8, -2.0) * s,
		gear_anchor + Vector2(3.2, 3.2) * s,
		gear_anchor + Vector2(-3.2, 3.2) * s
	]), Color("#d0a45f"))
	draw_line(gear_anchor + Vector2(-2.2, -0.5) * s, gear_anchor + Vector2(2.2, -0.5) * s, Color("#f0d59a"), 0.9 * s, true)
	for carabiner in range(2):
		var carabiner_pos := gear_anchor + Vector2(float(carabiner) * 4.0 - 1.0, 4.0 + float(carabiner) * 1.5) * s
		draw_arc(carabiner_pos, 2.0 * s, 0.2, PI * 1.9, 14, Color("#dce5e8"), 1.15 * s, true)
		draw_line(carabiner_pos + Vector2(1.0, -1.4) * s, carabiner_pos + Vector2(2.0, -0.4) * s, Color("#e5c27d"), 0.8 * s, true)
	# A compact rope coil hangs from the opposite hip and sways with each climbing pull.
	var coil_sway: float = sin(animation_time * 2.0 + 0.8) * (1.2 if climbing else 0.35) * s
	var coil_center := center + Vector2(-11.0 + coil_sway, 10.0) * s
	for coil in range(3):
		draw_arc(coil_center + Vector2(float(coil) * 1.2, float(coil) * 1.1) * s, (2.8 - float(coil) * 0.35) * s, 0.0, TAU, 14, Color("#d7c19c"), 1.0 * s, true)
	# Emniyet karabinasi ve kemer tokasinda hareketle kayan metal yansimalari.
	var buckle_glint: float = 0.45 + 0.35 * sin(animation_time * 1.4 + 0.6)
	var buckle_center := center + Vector2(0, 4) * s
	draw_line(buckle_center + Vector2(-1.8, -2.0) * s, buckle_center + Vector2(1.2, -2.0) * s, Color("#fff0c5", buckle_glint), 0.9 * s, true)
	draw_circle(buckle_center + Vector2(2.0, 2.0) * s, 0.65 * s, Color("#fff0c5", buckle_glint * 0.85))
	# Yuk cekiste emniyet ipi hafif gerilir; gevseme aninda kucuk bir yay cizer.
	var rope_sway: float = sin(animation_time * 1.1 + 0.8) * (1.2 if climbing else 2.4)
	var rope_wind: float = sin(animation_time * 0.82 + 0.35) * (2.4 if climbing else 1.1) * s
	var rope_anchor := center + Vector2(12 + reach * 0.35 + rope_wind * 0.55, -31) * s
	var rope_mid := center + Vector2(7 + reach * 0.18 + rope_sway + rope_wind, -17) * s
	draw_line(center + Vector2(1, -1) * s, rope_mid, Color("#dfc9a5", 0.46), 1.0 * s, true)
	draw_line(rope_mid, rope_anchor, Color("#dfc9a5", 0.46), 1.0 * s, true)
	# Tiny grit kicks away from the boots as body weight settles onto the ledge.
	if grip_settle > 0.0:
		var impact: float = 1.0 - grip_settle
		var dust_alpha: float = grip_settle * 0.58
		for chip in range(5):
			var side: float = -1.0 if chip % 2 == 0 else 1.0
			var spread: float = float(chip / 2) * 3.0 + impact * 8.0
			var dust_pos := center + Vector2(side * (10.0 + spread), 29.0 + impact * (5.0 + float(chip % 3) * 2.0)) * s
			draw_circle(dust_pos, (1.0 + float(chip % 2) * 0.7) * s, Color(0.72, 0.67, 0.60, dust_alpha))
		draw_line(center + Vector2(-9, 28) * s, center + Vector2(-15, 31 + impact * 4) * s, Color(0.78, 0.72, 0.65, dust_alpha), 1.1 * s, true)
		draw_line(center + Vector2(9, 28) * s, center + Vector2(15, 31 + impact * 4) * s, Color(0.78, 0.72, 0.65, dust_alpha), 1.1 * s, true)

func draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(24):
		var angle := TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
