extends Node3D

const Course = preload("res://course.gd")
const COLORS = ["13e9cd","ff659c","ffb52e","ae79ff","79e4ff","a4ec40"]
const NAMES = ["Okyanus","Sakura","Mango","Ametist","Buz","Limon"]
const INK = Color("162552")
const STEP = 11.0
var level = 1
var coins = 0
var owned = [0]
var skin = 0
var mode = "menu"
var course
var track = Node3D.new()
var wave = Node3D.new()
var camera = Camera3D.new()
var ui = Control.new()
var panel = Control.new()
var hud
var value_label
var fill
var gates = []
var blobs = []
var slime = StandardMaterial3D.new()
var distance = 0.0
var destination = 0.0
var amount = 20
var index = 0
var time = 0.0
var pouring = 0.0
var player = AudioStreamPlayer.new()

func _ready():
	var cfg = ConfigFile.new()
	if cfg.load("user://tide.cfg") == OK:
		level = cfg.get_value("game","level",1)
		coins = cfg.get_value("game","coins",0)
		owned = cfg.get_value("game","owned",[0])
		skin = cfg.get_value("game","skin",0)
	add_child(track)
	add_child(wave)
	add_child(camera)
	add_child(player)
	camera.fov = 68
	camera.rotation_degrees.x = -36
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("88dbff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.77
	camera.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-30,0)
	sun.light_energy = 0.85
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = label(ui,"",28,25)
	value_label = label(ui,"",34,0)
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	slime.roughness = 0.16
	slime.metallic = 0.18
	for i in range(27):
		blobs.append(shape(wave,Vector3.ZERO,Vector3.ONE,slime,1))
	for side in [-1,1]:
		shape(wave,Vector3(side*0.33,0.92,0.70),Vector3(0.27,0.36,0.24),INK,1)
		shape(wave,Vector3(side*0.33,1.00,0.80),Vector3.ONE*0.1,Color.WHITE,1)
	reset()
	menu()

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("game","level",level)
	cfg.set_value("game","coins",coins)
	cfg.set_value("game","owned",owned)
	cfg.set_value("game","skin",skin)
	cfg.save("user://tide.cfg")

func tone(freq):
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 22050
	var data = PackedByteArray()
	for i in range(4000):
		data.append(int(55*sin(TAU*freq*i/22050.0)*(1-i/4000.0)) & 255)
	stream.data = data
	player.stream = stream
	player.play()

func shape(parent,pos,size3,color,kind=0):
	var obj = MeshInstance3D.new()
	if kind == 1:
		var ball = SphereMesh.new()
		ball.radial_segments = 16
		ball.rings = 8
		obj.mesh = ball
	elif kind == 2:
		var cylinder = CylinderMesh.new()
		cylinder.height = 1
		obj.mesh = cylinder
	else:
		obj.mesh = BoxMesh.new()
	if color is Material:
		obj.material_override = color
	else:
		var mat = StandardMaterial3D.new()
		mat.albedo_color = color
		if color.a < 1:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		obj.material_override = mat
	parent.add_child(obj)
	obj.position = pos
	obj.scale = size3
	return obj

func sign3(parent,pos,caption):
	var sign_node = Label3D.new()
	parent.add_child(sign_node)
	sign_node.position = pos
	sign_node.text = caption
	sign_node.font_size = 80
	sign_node.pixel_size = 0.015
	sign_node.outline_size = 16
	sign_node.outline_modulate = INK
	sign_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return sign_node

func reset():
	for child in track.get_children():
		child.queue_free()
	gates.clear()
	course = Course.generate(level)
	amount = 20
	distance = 0
	destination = 0
	index = 0
	wave.position = Vector3.ZERO
	wave.scale = Vector3.ONE
	wave.show()
	slime.albedo_color = Color(COLORS[skin])
	var length = STEP*(course.rows.size()+1)
	shape(track,Vector3(0,-2,-length/2),Vector3(120,0.3,length+110),Color("36b7e5"))
	shape(track,Vector3(0,-0.32,3-length/2),Vector3(8,0.64,length+6),Color("d5edff"))
	for side in [-1,1]:
		shape(track,Vector3(side*4,0,3-length/2),Vector3(0.18,0.35,length+6),Color.WHITE)
		for j in range(16):
			shape(track,Vector3(side*(8+3*sin(j*4.1)), -1.9,-j*10),Vector3(3,2+j%4,3),Color("49dfca"),1)
	for j in range(int(length/2)):
		shape(track,Vector3(0,0.012,-2*j),Vector3(0.09,0.02,1),Color.WHITE)
	for j in range(course.rows.size()):
		var gate = Node3D.new()
		track.add_child(gate)
		gate.position.z = -STEP*(j+1)
		gates.append(gate)
		for k in range(2):
			var op = course.rows[j][k]
			var x = k*4-2
			var tint = Color("087cd9") if op[0]%2 == 0 else Color("ed385d")
			shape(gate,Vector3(x,1.55,0),Vector3(3.89,3.1,0.12),Color(tint,0.7))
			shape(gate,Vector3(x,3.1,0),Vector3(3.9,0.14,0.23),tint)
			sign3(gate,Vector3(x,1.75,0.2),["+","−","×","÷"][op[0]]+str(op[1]))
	var z = -length-3.1
	shape(track,Vector3(0,-0.78,z),Vector3(6,0.25,6),INK,2)
	shape(track,Vector3(0,0.75,z),Vector3(6,3,6),Color(0.85,1,1,0.29),2)
	for j in range(32):
		var angle = TAU*j/32
		var rim = shape(track,Vector3(3*sin(angle),2.25,z+3*cos(angle)),Vector3(0.61,0.16,0.19),Color.WHITE)
		rim.rotation.y = angle
	fill = shape(track,Vector3(0,-0.6,z),Vector3(5.8,0.02,5.8),slime,2)
	sign3(track,Vector3(0,3.5,z-2),"HEDEF  "+str(course.goal))
	update_hud()

func label(parent,caption,font,y):
	var item = Label.new()
	parent.add_child(item)
	item.text = caption
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size",font)
	item.add_theme_color_override("font_outline_color",INK)
	item.add_theme_constant_override("outline_size",9)
	item.anchor_left = 0.5
	item.anchor_right = 0.5
	item.position = Vector2(-265,y)
	item.size = Vector2(530,52)
	return item

func button(caption,y,action,accent=false):
	var b = Button.new()
	panel.add_child(b)
	b.text = caption
	b.position = Vector2(-192,y)
	b.size = Vector2(384,66)
	var box = StyleBoxFlat.new()
	box.bg_color = Color("ffe46a") if accent else INK
	box.set_corner_radius_all(23)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0,4)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,box)
		b.add_theme_color_override("font_"+state+"_color",INK if accent else Color.WHITE)
	b.add_theme_color_override("font_color",INK if accent else Color.WHITE)
	b.add_theme_font_size_override("font_size",25)
	b.pressed.connect(action)

func clear_panel():
	for child in panel.get_children():
		child.queue_free()
	hud.visible = mode == "run"
	value_label.visible = hud.visible

func menu():
	mode = "menu"
	clear_panel()
	label(panel,"SLIME",82,-365)
	label(panel,"TIDE",82,-288).modulate = Color("ffe46a")
	label(panel,"Bölüm %d    •    %d altın" % [level,coins],25,-165)
	button("OYNA",182,start,true)
	button("GÖRÜNÜMLER",262,shop)
	label(panel,"Yana sürükle ve kabı doldur",22,340)

func shop():
	mode = "shop"
	clear_panel()
	label(panel,"Mağaza   •   %d altın" % coins,32,-386)
	for i in range(COLORS.size()):
		var status = "Seçili" if skin == i else ("Seç" if i in owned else "%d altın" % (i*50))
		button(NAMES[i]+"   •   "+status,-309+i*77,buy.bind(i),skin == i)
	button("GERİ",291,menu)

func buy(i):
	if i not in owned:
		if coins < i*50:
			tone(140)
			return
		coins -= i*50
		owned.append(i)
	skin = i
	slime.albedo_color = Color(COLORS[i])
	save_game()
	tone(800)
	shop()

func start():
	reset()
	mode = "run"
	clear_panel()

func update_hud():
	hud.text = "Bölüm %d    •    Hedef %d    •    %d/%d" % [level,course.goal,index,course.rows.size()]
	value_label.text = str(amount)

func _input(event):
	if mode != "run":
		return
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		if event.device != -1:
			destination = clampf(destination+event.relative.x*0.024,-2.6,2.6)

func finish(won):
	mode = "result"
	clear_panel()
	label(panel,"HARİKA!" if won else "TEKRAR DENE",49,-280)
	label(panel,"%d / %d" % [amount,course.goal],36,-202)
	if won:
		coins += 25
		level += 1
		save_game()
		label(panel,"+25 altın",29,-137)
	tone(980 if won else 150)
	button("SONRAKİ BÖLÜM" if won else "YENİDEN",193,start,true)
	button("ANA MENÜ",274,back)

func back():
	reset()
	menu()

func _process(delta):
	time += delta
	var dt = minf(delta,0.05)
	if mode == "run":
		destination = clampf(destination+Input.get_axis("ui_left","ui_right")*dt*10,-2.6,2.6)
		wave.position.x = move_toward(wave.position.x,destination,dt*16)
		distance += dt*minf(11,5+level*0.2)
		wave.position.z = -distance
		if index < gates.size() and distance >= (index+1)*STEP:
			var op = course.rows[index][int(wave.position.x>=0)]
			var old = amount
			amount = Course.apply(amount,op)
			tone(660 if amount>old else 260)
			gates[index].hide()
			index += 1
			update_hud()
			if amount == 0:
				wave.hide()
				finish(false)
		elif distance >= (gates.size()+1)*STEP-2:
			mode = "pour"
			pouring = 0
			clear_panel()
	elif mode == "pour":
		pouring = minf(1,pouring+dt*0.85)
		wave.position.x = move_toward(wave.position.x,0,dt*6)
		wave.position.z = -distance-5*pouring
		wave.position.y = 3.3*sin(PI*pouring)
		wave.scale = Vector3.ONE*maxf(0.01,1-pouring*pouring)
		fill.scale.y = maxf(0.02,2.8*minf(1,float(amount)/course.goal)*pouring)
		fill.position.y = -0.6+fill.scale.y/2
		if pouring >= 1:
			wave.hide()
			finish(amount>=course.goal)
	camera.position = Vector3(0,9,9-distance)
	value_label.position = camera.unproject_position(wave.position+Vector3(0,1.5,0))-Vector2(265,45)
	var width = clampf(sqrt(amount/20.0),0.6,2.1)
	for i in range(blobs.size()):
		var row = floori(i/3.0)
		var u = i%3-1
		var pulse = sin(time*7+row*0.86+u)
		var r = (1-row*0.078)*(1-absf(u)*0.24)
		blobs[i].position = Vector3(u*width*0.55+sin(time*5-row)*row*0.025,0.28+0.09*pulse,row*0.39)
		blobs[i].scale = Vector3((0.8+width*0.75)*r,(1.37+0.19*pulse)*r,1.75*r)
