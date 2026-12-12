extends Node3D

const Course = preload("res://course.gd")
const COLORS = ["13e9cd","ff659c","ffb52e","ae79ff","79e4ff","a4ec40"]
const NAMES = ["Okyanus","Sakura","Mango","Ametist","Buz","Limon"]
const INK = Color("162552")
const STEP = 13.5
const Skins = preload("res://skins.gd")
var collection = []
var bands = []
var sparks = []
var crest = []
var foam = []
var roll = 0.0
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
var audio = preload("res://sounds.gd").new()
var velocity = 0.0
var bounce = 0.0
var impulse = 0.0
var size_factor = 1.0
var trail = []
var pickups = []
var particles = []
var streams = []
var pool
var cup_z = 0.0
var spill = 0.0
var streak = 0
var bonus = 0
var speed = 0.0
var shake = 0.0
var progress = ProgressBar.new()
var combo
var tail_length = 3.35
var faces = []
var crown = Node3D.new()
var charge = 0
var tide = 0
var broken = 0
var broken_total = 0
var pulse = 1.0
var breaker = Node3D.new()
var teeth = []
var pearls = []
var power = Button.new()
var eyes = Node3D.new()
var shadow
var quiet = Button.new()
var themes = [
	["107bc1","45f4e2","9cebd6","e1f6ff"],
	["572576","ff7088","ffb274","ffe4cf"],
	["152564","6257ee","b783ff","dedcff"]
]

const languages = preload("res://locale_data.gd").ROWS
var words = PackedStringArray()
var language = "en"
var lang_button = Button.new()
var privacy_button = Button.new()
var bridge
var activity
var ad_button
var ad_clock = 0.0

func use_locale(code):
	if code=="":
		code = OS.get_locale().replace("-","_")
		if code.begins_with("zh") and ("TW" in code or "HK" in code or "Hant" in code):
			code = "zh_TW"
	if not languages.has(code):
		code = code.get_slice("_",0)
	language = code if languages.has(code) else "en"
	words = languages[language].split("|")
	TranslationServer.set_locale(language)
	quiet.text = words[21]+(" −" if audio.muted else " +")
	lang_button.text = words[0]+" ▾"

func select_language(code):
	use_locale(code)
	save_game()
	reset()
	menu()

func language_menu():
	mode = "language"
	clear_panel()
	var scroll = ScrollContainer.new()
	panel.add_child(scroll)
	scroll.position = Vector2(-215,-365)
	scroll.size = Vector2(430,650)
	var grid = GridContainer.new()
	grid.columns = 2
	scroll.add_child(grid)
	for code in languages:
		var b = Button.new()
		b.text = languages[code].get_slice("|",0)
		b.custom_minimum_size = Vector2(200,68)
		b.add_theme_font_size_override("font_size",19)
		b.pressed.connect(select_language.bind(code))
		grid.add_child(b)
	button(words[9],312,menu)

func init_ads():
	if OS.get_name()!="Android" or not Engine.has_singleton("AndroidRuntime"):
		return
	if not OS.has_feature("admob"):
		return
	bridge = JavaClassWrapper.wrap("com.mesflit.tide.TideAds")
	if bridge:
		activity = Engine.get_singleton("AndroidRuntime").getActivity()
		bridge.begin(activity)

func refresh_ads():
	if not bridge:
		return
	privacy_button.visible = mode=="menu" and bridge.privacyRequired()
	var extra = bridge.collectReward()
	if extra>0:
		coins += extra
		save_game()
		audio.play("chime")
		if is_instance_valid(ad_button):
			ad_button.text = "+%d %s" % [extra,words[4]]
			ad_button.disabled = true

func double_reward(reward):
	if bridge and bridge.available():
		ad_button.disabled = true
		bridge.show(activity,reward)

func _ready():
	var cfg = ConfigFile.new()
	if cfg.load("user://tide.cfg") == OK:
		broken_total = cfg.get_value("game","broken",0)
		level = cfg.get_value("game","level",1)
		coins = cfg.get_value("game","coins",0)
		owned = cfg.get_value("game","owned",[0])
		collection = cfg.get_value("game","collection",[])
		skin = cfg.get_value("game","skin",0)
	add_child(track)
	add_child(wave)
	add_child(camera)
	add_child(audio)
	camera.far = 84
	camera.fov = 68
	camera.rotation_degrees.x = -36
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("88dbff")
	env.fog_enabled = true
	env.fog_density = 0.009
	env.fog_light_color = Color("bdeaff")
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
	ui.layout_direction = Control.LAYOUT_DIRECTION_LTR
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = label(ui,"",25,36)
	combo = label(ui,"",24,112)
	ui.add_child(progress)
	progress.anchor_left = 0.1
	progress.anchor_right = 0.9
	progress.offset_top = 94
	progress.offset_bottom = 106
	progress.show_percentage = false
	for key in ["background","fill"]:
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(8)
		style.bg_color = INK if key=="background" else Color("ffcf39")
		progress.add_theme_stylebox_override(key,style)
	ui.add_child(quiet)
	quiet.position = Vector2(18,42)
	quiet.size = Vector2(165,54)
	ui.add_child(lang_button)
	lang_button.anchor_left = 1
	lang_button.position = Vector2(ui.size.x-221,42)
	lang_button.size = Vector2(204,54)
	lang_button.pressed.connect(language_menu)
	ui.add_child(privacy_button)
	privacy_button.hide()
	privacy_button.position = Vector2(18,104)
	privacy_button.size = Vector2(180,48)
	privacy_button.pressed.connect(func(): bridge.settings(activity))
	quiet.pressed.connect(toggle_sound)
	audio.muted = cfg.get_value("game","muted",false)
	use_locale(cfg.get_value("game","language",""))
	init_ads()
	quiet.text = words[21]+(" −" if audio.muted else " +")
	value_label = label(ui,"",34,0)
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	slime.roughness = 0.16
	slime.metallic = 0.18
	slime.rim_enabled = true
	slime.rim = 0.65
	wave.add_child(eyes)
	shadow = shape(self,Vector3.ZERO,Vector3.ONE,Color(0.08,0.12,0.34,0.22),2)
	for i in range(46):
		bands.append(slime.duplicate())
		trail.append(0.0)
		blobs.append(shape(wave,Vector3.ZERO,Vector3.ONE,slime,1))
	for i in range(12):
		crest.append(shape(wave,Vector3.ZERO,Vector3.ONE,slime,1))
	for i in range(22):
		foam.append(shape(wave,Vector3.ZERO,Vector3.ONE,Color("ebffff"),1))
	for i in range(10):
		sparks.append(shape(wave,Vector3.ZERO,Vector3.ONE,Color("fff4ab"),1))
	make_face()
	wave.add_child(breaker)
	for j in range(9):
		teeth.append(shape(breaker,Vector3((j-4)*0.115,0,0),Vector3(0.21,0.8,1),Color("ffce38"),1))
	for j in range(3):
		pearls.append(shape(wave,Vector3.ZERO,Vector3.ONE*0.29,Color("ffc612"),1))
	ui.add_child(power)
	power.focus_mode = Control.FOCUS_NONE
	power.anchor_left = 0.5
	power.anchor_top = 1
	power.offset_left = -160
	power.offset_top = -122
	power.size = Vector2(320,78)
	power.add_theme_font_size_override("font_size",24)
	power.pressed.connect(activate_tide)
	reset()
	menu()

func make_face():
	for side in [-1,1]:
		var socket = Node3D.new()
		eyes.add_child(socket)
		socket.rotation.x = -0.58
		shape(socket,Vector3.ZERO,Vector3(0.72,0.86,0.65),Color.WHITE,1)
		var pupil = Node3D.new()
		socket.add_child(pupil)
		shape(pupil,Vector3.ZERO,Vector3(0.51,0.61,0.26),Color("285582"),1)
		shape(pupil,Vector3(0,0.024,0.054),Vector3(0.43,0.52,0.24),Color("0d1234"),1)
		shape(pupil,Vector3(-0.078,0.13,0.16),Vector3.ONE*0.145,Color.WHITE,1)
		shape(pupil,Vector3(0.085,-0.072,0.17),Vector3.ONE*0.068,Color.WHITE,1)
		shape(socket,Vector3(side*0.25,-0.33,0.12),Vector3(0.28,0.105,0.1),Color("ff8fac"),1)
		faces.append([socket,pupil,Vector2.ZERO,Vector2.ZERO,side])
	eyes.add_child(crown)
	crown.position = Vector3(0,2.04,0.28)
	var gold = Color("ffbd19")
	shape(crown,Vector3.ZERO,Vector3(0.93,0.2,0.93),gold,2)
	for j in range(6):
		var a = j*TAU/6
		var pin = shape(crown,Vector3(0.35*cos(a),0.2,0.35*sin(a)),Vector3(0.31,0.42,0.31),gold,2)
		pin.mesh.top_radius = 0.025
		shape(crown,pin.position+Vector3.UP*0.21,Vector3.ONE*0.12,Color("fe366d"),1)

func update_face(dt):
	var blink = 1.0-0.93*maxf(0,1-absf(fmod(time,3.85)-3.66)/0.105)
	for eye in faces:
		var side = eye[4]
		var goal = Vector2(-velocity*0.009,0.048*sin(roll*2+side*0.6)-impulse*0.031)
		eye[3] += ((goal-eye[2])*(146+side*14)-eye[3]*12)*dt
		eye[2] = (eye[2]+eye[3]*dt).limit_length(0.24)
		eye[0].position = Vector3(side*0.39+eye[2].x,1.35+eye[2].y,0.73)
		eye[0].scale.y = blink
		eye[1].position = Vector3(clampf(velocity*0.012,-0.096,0.096),-eye[2].y*0.34,0.27)
	crown.visible = broken_total>=10
	crown.rotation.z = sin(roll)*0.085

func activate_tide():
	if mode!="run" or charge<3 or tide>0 or index>=gates.size() or (index==gates.size()-1 and not pickups[index][0].visible):
		return
	charge = 0
	tide = mini(3,gates.size()-index-int(not pickups[index][0].visible))
	pulse = 0.0
	audio.play("splash",1.25,0)
	shake = 0.12
	update_hud()

func animate_tide(dt):
	pulse = minf(1.0,pulse+dt*1.75)
	for j in range(pearls.size()):
		var bead = pearls[j]
		bead.visible = j<charge and mode=="run"
		var segment = blobs[clampi(roundi((1.55+j*0.67)*45/tail_length),0,45)]
		bead.position = segment.position+Vector3(0,segment.scale.y*0.5+0.13,0)
	var active = tide>0 and mode=="run"
	breaker.visible = active
	if active:
		breaker.position = Vector3(0,0.65+0.15*sin(roll),lerpf(tail_length,-1.0,pulse))
		breaker.scale = Vector3(3.3,1.4,0.65)
		for i in range(teeth.size()):
			teeth[i].position.y = 0.38+0.32*sin(i+roll*2)

func save_game():
	var cfg = ConfigFile.new()
	cfg.set_value("game","broken",broken_total)
	cfg.set_value("game","language",language)
	cfg.set_value("game","level",level)
	cfg.set_value("game","coins",coins)
	cfg.set_value("game","owned",owned)
	cfg.set_value("game","skin",skin)
	cfg.set_value("game","collection",collection)
	cfg.set_value("game","muted",audio.muted)
	cfg.save("user://tide.cfg")

func toggle_sound():
	audio.muted = not audio.muted
	quiet.text = words[21]+(" −" if audio.muted else " +")
	audio.play("pop")
	save_game()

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
	sign_node.pixel_size = 0.015 if caption.length()<7 else 0.009
	sign_node.outline_size = 16
	sign_node.outline_modulate = INK
	sign_node.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return sign_node

func reset():
	pouring = 0
	for child in track.get_children():
		child.queue_free()
	gates.clear()
	pickups.clear()
	streams.clear()
	particles.clear()
	trail.fill(0.0)
	tail_length = 3.35
	tide = 0
	charge = 0
	broken = 0
	breaker.hide()
	velocity = 0
	bounce = 0
	impulse = 0
	spill = 0
	speed = 5.8
	streak = 0
	bonus = 0
	shake = 0
	size_factor = 1
	audio.beat = 0
	audio.clock = 0
	shadow.show()
	course = Course.generate(level)
	amount = 20
	distance = 0
	destination = 0
	index = 0
	wave.position = Vector3.ZERO
	wave.scale = Vector3.ONE
	wave.show()
	apply_skin()
	var length = STEP*(course.rows.size()+1)
	var palette = themes[int((level-1)/3.0)%3]
	var sea = ShaderMaterial.new()
	sea.shader = preload("res://sea.gdshader")
	sea.set_shader_parameter("deep",Color(palette[0]))
	sea.set_shader_parameter("light_water",Color(palette[1]))
	camera.environment.fog_light_color = Color(palette[3])
	shape(track,Vector3(0,-2,-length/2),Vector3(180,0.3,length+170),sea)
	shape(track,Vector3(0,-0.32,3-length/2),Vector3(8,0.64,length+6),Color(palette[3]))
	for side in [-1,1]:
		shape(track,Vector3(side*4,0,3-length/2),Vector3(0.18,0.35,length+6),Color.WHITE)
		for j in range(ceili(length/10)+1):
			shape(track,Vector3(side*(8+3*sin(j*4.1)), -1.9,-j*10),Vector3(3,2+j%4,3),Color(palette[2]),1)
			shape(track,Vector3(side*4,0.17,-j*10),Vector3(0.24,0.08,3),Color(palette[0]))
	for j in range(int(length/2)):
		shape(track,Vector3(0,0.012,-2*j),Vector3(0.09,0.02,1),Color.WHITE)
	for j in range(course.rows.size()):
		var gate = Node3D.new()
		track.add_child(gate)
		gate.position.z = -STEP*(j+1)
		gates.append(gate)
		make_pickup(j)
		for edge in [-4,0,4]:
			shape(gate,Vector3(edge,1.58,0),Vector3(0.11,3.24,0.18),Color.WHITE)
		for k in range(2):
			var op = course.rows[j][k]
			var x = k*4-2
			var tint = Color("087cd9") if op[0]%2 == 0 else Color("ed385d")
			shape(gate,Vector3(x,1.55,0),Vector3(3.89,3.1,0.12),Color(tint,0.53))
			shape(gate,Vector3(x,3.1,0),Vector3(3.9,0.14,0.23),tint)
			sign3(gate,Vector3(x,1.75,0.2),["+","−","×","÷"][op[0]]+str(op[1]))
	var z = -length-3.1
	cup_z = z
	pool = shape(track,Vector3(0,-1.77,z),Vector3.ONE,slime,2)
	pool.hide()
	for i in range(16):
		var angle = TAU*i/16
		var flow = shape(track,Vector3(3.06*sin(angle),2.3,z+3.06*cos(angle)),Vector3.ONE,slime,1)
		flow.hide()
		streams.append(flow)
	shape(track,Vector3(0,-0.78,z),Vector3(6,0.25,6),INK,2)
	shape(track,Vector3(0,0.75,z),Vector3(6,3,6),Color(0.85,1,1,0.29),2)
	for j in range(32):
		var angle = TAU*j/32
		var rim = shape(track,Vector3(3*sin(angle),2.25,z+3*cos(angle)),Vector3(0.61,0.16,0.19),Color.WHITE)
		rim.rotation.y = angle
	fill = shape(track,Vector3(0,-0.6,z),Vector3(5.8,0.02,5.8),slime,2)
	sign3(track,Vector3(0,3.5,z-2),words[13]+"  "+str(course.goal))
	update_hud()

func label(parent,caption,font,y):
	var item = Label.new()
	parent.add_child(item)
	item.text = caption
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size",mini(font,int(870.0/maxi(1,caption.length()))))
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
	b.add_theme_font_size_override("font_size",mini(25,int(610.0/maxi(1,caption.length()))))
	b.pressed.connect(action)
	return b

func clear_panel():
	for child in panel.get_children():
		child.queue_free()
	quiet.visible = mode == "menu"
	lang_button.visible = quiet.visible
	privacy_button.text = words[22]
	privacy_button.hide()
	hud.visible = mode == "run"
	progress.visible = hud.visible
	combo.visible = hud.visible
	value_label.visible = hud.visible
	power.visible = hud.visible and index<gates.size()

func menu():
	mode = "menu"
	clear_panel()
	label(panel,"SLIME",82,-365)
	label(panel,"TIDE",82,-288).modulate = Color("ffe46a")
	label(panel,"%s %d  •  %d %s" % [words[3],level,coins,words[4]],25,-165)
	button(words[1],182,start,true)
	button(words[2],262,shop)
	label(panel,words[5],22,340)

func shop():
	mode = "shop"
	clear_panel()
	label(panel,words[6]+"  •  "+str(coins)+" "+words[4],34,-403)
	label(panel,words[29],22,-348)
	for i in range(Skins.COST.size()):
		button("%d %s  •  %s +" % [Skins.COST[i],words[4],words[24+i]],-274+i*82,offer.bind(i),i==0)
	button(words[7]+"  •  %d" % (owned.size()+collection.size()),175,library)
	button(words[8],253,classic)
	button(words[9],331,menu)

func classic():
	mode = "classic"
	clear_panel()
	label(panel,words[8]+"  •  "+str(coins)+" "+words[4],32,-386)
	for i in range(COLORS.size()):
		var status = "✓" if skin == i else (words[10] if i in owned else str(i*50)+" "+words[4])
		button(skin_name(i)+"   •   "+status,-309+i*77,buy.bind(i),skin == i)
	button(words[9],291,shop)

func buy(i):
	if i not in owned:
		if coins < i*50:
			audio.play("drop")
			return
		coins -= i*50
		owned.append(i)
	equip(i)

func offer(tier):
	mode = "offer"
	clear_panel()
	var cost = Skins.COST[tier]
	label(panel,words[11]+" • "+str(cost)+" "+words[4],34,-386)
	label(panel,words[4]+"  "+str(coins),24,-320)
	for i in range(Skins.RANK.size()):
		var odds = Skins.ODDS[tier][i]
		var line = label(panel,"%s     %%%d" % [words[24+i],odds],27,-247+i*51)
		if odds==0:
			line.modulate.a = 0.5
	label(panel,words[29],20,145)
	if coins>=cost:
		button(words[11]+" • "+str(cost)+" "+words[4],214,craft.bind(tier),true)
	else:
		label(panel,"−"+str(cost-coins)+" "+words[4],26,214)
	button(words[9],302,shop)

func craft(tier):
	if mode!="offer" or coins<Skins.COST[tier]:
		return
	coins -= Skins.COST[tier]
	collection.append(Skins.generate(tier,collection.size()+1))
	equip(COLORS.size()+collection.size()-1,true)

func library(page=0):
	mode = "library"
	clear_panel()
	var total = collection.size()+owned.size()
	var pages = ceili(total/5.0)
	label(panel,words[7]+"  •  %d / %d" % [page+1,pages],31,-391)
	for j in range(5):
		var k = page*5+j
		if k>=total:
			break
		var id = COLORS.size()+collection.size()-1-k if k<collection.size() else owned[k-collection.size()]
		button(skin_name(id),-315+j*75,equip.bind(id),id==skin)
	if page>0:
		button(words[9],110,library.bind(page-1))
	if page+1<pages:
		button(words[12],188,library.bind(page+1))
	button(words[9],291,shop)

func skin_name(id):
	if id<COLORS.size():
		return NAMES[id] if language=="tr" else ["Ocean","Sakura","Mango","Amethyst","Ice","Lemon"][id]
	var k = id-COLORS.size()
	return words[24+collection[k].rank]+" • "+Skins.STYLE[collection[k].pattern]+" #"+str(k+1)

func equip(id,fresh=false):
	skin = id
	apply_skin()
	save_game()
	mode = "preview"
	clear_panel()
	audio.play("chime",1.25 if fresh else 1.0)
	label(panel,words[2]+(" +" if fresh else " ✓"),32,-302)
	label(panel,skin_name(id),30,-231).modulate = Color("ffe46a")
	label(panel,str(coins)+" "+words[4],23,-162)
	button(words[1],195,start,true)
	button(words[6],278,shop)

func apply_skin():
	var classic_skin = skin<COLORS.size()
	for i in range(blobs.size()):
		blobs[i].material_override = slime if classic_skin else bands[i]
	for i in range(crest.size()):
		crest[i].material_override = slime if classic_skin else bands[i]
	if classic_skin:
		slime.albedo_color = Color(COLORS[skin])
	else:
		var data = collection[skin-COLORS.size()]
		slime.albedo_color = Color.from_hsv(data.hue,0.83,1)
		for mat in bands:
			mat.emission_enabled = data.rank>=2
			mat.metallic = 0.08+data.rank*0.09
			mat.rim = 0.45+data.rank*0.13
	animate_skin()

func animate_skin():
	var data = null if skin<COLORS.size() else collection[skin-COLORS.size()]
	var count = 0
	if data!=null:
		var phase = time*data.rate
		for i in range(bands.size()):
			var t = float(i)/(bands.size()-1)
			var f = t
			if data.rank>=1:
				f = 0.5+0.5*sin(phase*2+t*(4+data.pattern))
			var hue = data.hue+data.shift*f
			if data.rank==4:
				hue += phase*0.1+0.48*t
			var tint = Color.from_hsv(fposmod(hue,1),0.74+0.18*f,1)
			bands[i].albedo_color = tint
			if data.rank>=2:
				bands[i].emission = tint*(0.18+0.13*f)
		if data.rank>=3:
			count = 5 if data.rank==3 else 10
	for i in range(sparks.size()):
		var star = sparks[i]
		star.visible = i<count
		if i<count:
			var a = time*1.8+TAU*i/count
			star.position = Vector3(cos(a)*1.35*size_factor,0.95+0.6*sin(3*a+time),1.22+1.58*sin(a))
			star.scale = Vector3.ONE*(0.09+0.055*sin(a*5+time))

func start():
	reset()
	mode = "run"
	clear_panel()

func update_hud():
	hud.text = "%s %d • %s %d • %d/%d" % [words[3],level,words[13],course.goal,index,course.rows.size()]
	value_label.text = str(amount)
	progress.value = minf(100,100.0*amount/course.goal)
	combo.text = "×%d   •   +%d %s" % [streak,bonus,words[4]] if bonus else words[14]
	power.visible = mode=="run" and index<gates.size() and (index<gates.size()-1 or pickups[index][0].visible)
	power.disabled = charge<3 or tide>0
	power.text = words[15]+"  %d/3" % charge
	if charge==3:
		power.text = "▶ "+words[15]+"!"
	if tide>0:
		power.text = words[16]+"  •  %d" % tide
	power.modulate = Color("ffe265") if tide>0 or charge==3 else Color.WHITE

func _input(event):
	if mode != "run":
		return
	if event.is_action_pressed("ui_accept"):
		activate_tide()
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		if event.device != -1:
			destination = clampf(destination+event.relative.x*0.024,-2.6,2.6)

func make_pickup(j):
	var root = Node3D.new()
	track.add_child(root)
	var side = 1 if (level+j)%2==0 else -1
	root.position = Vector3(2*side,0.82,-STEP*(j+0.5))
	var ring = MeshInstance3D.new()
	ring.mesh = TorusMesh.new()
	ring.mesh.inner_radius = 0.48
	ring.mesh.outer_radius = 0.67
	ring.rotation.x = PI/2
	var gold = StandardMaterial3D.new()
	gold.albedo_color = Color("ffad11")
	gold.emission_enabled = true
	gold.emission = Color("ff9500")
	gold.emission_energy_multiplier = 0.45
	ring.material_override = gold
	root.add_child(ring)
	shape(root,Vector3.ZERO,Vector3(0.52,0.78,0.52),gold,1)
	shape(root,Vector3(-0.09,0.15,0.21),Vector3.ONE*0.14,Color.WHITE,1)
	var hazard = Node3D.new()
	track.add_child(hazard)
	hazard.position = Vector3(-2*side,0,root.position.z)
	hazard.visible = (level>1 or j>=3) and (j%3!=0 or level>=5)
	var kind = (j+level)%4
	var moving = Node3D.new()
	hazard.add_child(moving)
	if hazard.visible:
		var red = Color("f33457")
		var amber = Color("ff882c")
		shape(hazard,Vector3(0,0.045,0),Vector3(1.78,0.09,1.08),INK)
		match kind:
			0:
				for i in range(3):
					var spike = shape(moving,Vector3((i-1)*0.54,0.58,0),Vector3(0.58,1.05,0.58),red,2)
					spike.mesh.top_radius = 0
			1:
				shape(moving,Vector3.ZERO,Vector3(1.68,0.83,0.8),amber)
				for x in [-0.52,0,0.52]:
					shape(moving,Vector3(x,0,0.41),Vector3(0.22,0.8,0.03),INK).rotation.z = -0.28
			2:
				moving.position.y = 0.7
				shape(moving,Vector3.ZERO,Vector3(1.12,1.64,1.12),red,2).rotation.z = PI/2
				for k in range(6):
					var a = TAU*k/6
					shape(moving,Vector3(0,0.54*cos(a),0.54*sin(a)),Vector3(1.7,0.14,0.14),Color("ffda49")).rotation.x = a
			3:
				shape(moving,Vector3(0,0.12,0),Vector3(1.82,0.15,1.82),Color("5621ad"),2)
				for k in range(9):
					var a = k*0.96
					shape(moving,Vector3(sin(a)*k*0.09,0.25,cos(a)*k*0.09),Vector3.ONE*(0.13+k*0.023),Color("ff6ed9"),1)
	pickups.append([root,hazard,kind,moving])

func move_hazard(j):
	var pair = pickups[j]
	if not pair[1].visible:
		return
	var phase = time*3+j
	match pair[2]:
		1: pair[3].position.y = 0.51+1.27*(1+sin(phase))
		2:
			pair[1].position.x = signf(pair[1].position.x)*(2.1+0.48*sin(phase))
			pair[3].rotation.x = phase*2
		3: pair[3].rotation.y = -phase*2.4

func hit_hazard(pair):
	if tide>0:
		pair[1].hide()
		broken += 1
		amount += maxi(3,ceili(amount*0.05))
		bonus += 8
		burst(pair[1].position+Vector3.UP,18,true)
		audio.play("splash",1.5)
		feedback(true)
		return
	var loss = [0.18,0.26,0.14,0.10][pair[2]]
	amount = maxi(0,amount-ceili(amount*loss))
	if pair[2]==2:
		velocity = -signf(wave.position.x)*13
	elif pair[2]==3:
		speed = 3.3
	feedback(false)
	if amount==0:
		finish(false)

func burst(pos,n,gold=false):
	for i in range(n):
		var radius = randf_range(0.09,0.28)
		var ball = shape(track,pos,Vector3.ONE*radius,Color("ffbe21") if gold else slime,1)
		var dir = Vector3(randf_range(-3.2,3.2),randf_range(2,6),randf_range(-3,3))
		particles.append([ball,dir,0.7,radius])

func animate_drops(dt):
	for i in range(particles.size()-1,-1,-1):
		var d = particles[i]
		d[1].y -= dt*16
		d[0].position += d[1]*dt
		d[2] -= dt
		if d[2]<=0:
			d[0].queue_free()
			particles.remove_at(i)
		else:
			d[0].scale = Vector3.ONE*d[3]*minf(1,d[2]*4)

func feedback(good):
	impulse = 6.0 if good else -7.0
	shake = 0.08 if good else 0.21
	burst(wave.position+Vector3.UP*0.55,10)
	audio.play("pop" if good else "drop",1+minf(0.5,streak*0.08))
	value_label.modulate = Color("80ffcb") if good else Color("ff6980")
	value_label.create_tween().tween_property(value_label,"modulate",Color.WHITE,0.45)
	update_hud()

func collect():
	var pair = pickups[index]
	var gem = pair[0]
	if not gem.visible:
		return
	gem.hide()
	if absf(wave.position.x-gem.position.x)<0.97:
		streak += 1
		if tide==0:
			charge = mini(3,charge+1)
		bonus += mini(5,streak)
		amount += 2
		burst(gem.position,8,true)
		audio.play("chime",1+0.1*mini(5,streak))
		impulse = 3
	else:
		streak = 0
		if pair[1].visible and absf(wave.position.x-pair[1].position.x)<0.95:
			if tide>0 or pair[2]!=1 or pair[3].position.y<1.95:
				hit_hazard(pair)
	if tide>0:
		tide -= 1
	update_hud()

func finish(won):
	mode = "result"
	clear_panel()
	var extra = maxi(0,amount-course.goal)
	var reward = 25+bonus+mini(30,floori(40.0*extra/course.goal))
	label(panel,(words[17]+" +" if extra else words[17]) if won else words[18],49,-315)
	label(panel,"%d / %d" % [amount,course.goal],36,-240)
	if won:
		var unlocked = broken_total<10 and broken_total+broken>=10
		broken_total += broken
		if bridge and bridge.available():
			ad_button = button(words[23]+"  •  2× "+words[4],45,double_reward.bind(reward))
		elif bridge:
			bridge.retry(activity)
		coins += reward
		level += 1
		save_game()
		label(panel,"+%d " % reward+words[4],29,-178)
		if extra:
			label(panel,"Slime +%d" % extra,22,-129)
		label(panel,words[20]+" ✓" if unlocked else (words[20]+" %d/10" % broken_total if broken_total<10 else words[16]+" ×%d" % broken),22,122)
		audio.play("chime",1.5)
	else:
		audio.play("drop",0.7)
		if amount == 0:
			wave.hide()
			shadow.hide()
	button(words[12] if won else words[18],193,start,true)
	button(words[19],274,back)

func back():
	reset()
	menu()

func run_step(dt):
	destination = clampf(destination+Input.get_axis("ui_left","ui_right")*dt*14,-2.6,2.6)
	velocity += ((destination-wave.position.x)*220-velocity*25)*dt
	wave.position.x = clampf(wave.position.x+velocity*dt,-2.7,2.7)
	var target_speed = minf(10.8,6.4+level*0.22+index*0.115+minf(streak*0.2,0.6))
	speed = move_toward(speed,target_speed,dt*3)
	distance += dt*speed
	wave.position.z = -distance
	audio.groove(dt,speed)
	if index < gates.size():
		if distance >= (index+0.5)*STEP:
			collect()
		if distance >= (index+1)*STEP:
			var op = course.rows[index][int(wave.position.x>=0)]
			var old = amount
			amount = Course.apply(amount,op)
			gates[index].hide()
			index += 1
			feedback(amount>=old)
			if amount == 0:
				finish(false)
	elif distance >= (gates.size()+1)*STEP-2:
		mode = "pour"
		pouring = 0
		clear_panel()
		shadow.hide()
		audio.play("pop",0.75)

func pour_step(dt):
	var before = pouring
	pouring += dt
	var flight = minf(1,pouring/0.85)
	wave.position.x = move_toward(wave.position.x,0,dt*6)
	wave.position.z = -distance-5*flight
	wave.position.y = 3.65*sin(PI*flight)
	wave.scale = Vector3.ONE*maxf(0.01,1-pow(flight,5))
	if before<0.73 and pouring>=0.73:
		audio.play("splash",0.8,0)
		burst(Vector3(0,1,cup_z),25)
		shake = 0.14
	var ratio = float(amount)/course.goal
	var poured = smoothstep(0.72,1.7,pouring)*ratio
	fill.scale.y = maxf(0.02,2.86*minf(1,poured))
	fill.position.y = -0.6+fill.scale.y/2
	if poured > 1 and spill==0:
		burst(Vector3(0,2.5,cup_z),32)
		audio.play("splash",1.18,0)
		audio.play("chime")
	if poured>1:
		spill += dt
		var strength = minf(1,(ratio-1)*2)
		var n = mini(16,3+ceili(13*strength))
		for i in range(n):
			var flow = streams[(i*7)%16]
			flow.show()
			var h = 4.35*clampf((spill-i*0.014)*2.4,0.02,1)
			flow.position.y = 2.42-h/2
			flow.scale = Vector3(0.46+strength*0.56,h+0.36,0.6+strength*0.43)
		if spill>0.35:
			pool.show()
			var r = 6+smoothstep(0.35,1.1,spill)*(1.4+strength*3)
			pool.scale = Vector3(r,0.17,r)
	if pouring>=1.95 and (ratio<=1 or spill>1.12):
		wave.hide()
		finish(amount>=course.goal)

# The crest curls toward -Z. Foam travels up the back and over the lip.
func roll_wave(dt,height,squash):
	var pace = speed if mode=="run" else 3.0
	roll = fposmod(roll+dt*(2.3+0.44*pace),TAU*2)
	var lift = 0.5+0.5*sin(roll)
	var radius = 0.61+0.15*lift
	var breadth = size_factor/sqrt(squash)
	var bank = clampf(-velocity*0.012,-0.19,0.19)
	var end = 2.85+1.13*lift
	for i in range(crest.size()):
		var u = i/float(crest.size()-1)
		var a = lerpf(-1.3,end,u)
		var size_x = breadth*(2.08-0.76*u*u)
		var thickness = 0.86-0.43*u
		var segment = crest[i]
		segment.position = Vector3(-bank*u, (1.02+radius*sin(a))*height, radius*cos(a)-0.42)
		segment.rotation = Vector3(a,0,bank)
		segment.scale = Vector3(size_x,thickness,thickness*1.16)
	for i in range(foam.size()):
		var u = fposmod(roll/TAU+i*0.381966,1.0)
		var a = lerpf(-0.52,3.65,u)
		var across = sin(i*13.5)*0.82
		var edge = radius+0.33*sqrt(1-across*across)
		var pos = Vector3(across*breadth,(1.02+edge*sin(a))*height,edge*cos(a)-0.42)
		pos.y += bank*pos.x
		foam[i].position = pos
		foam[i].scale = Vector3.ONE*(0.015+0.125*sin(PI*u)*(0.7+0.3*cos(i)))
	eyes.position = Vector3(0,(0.09+0.08*lift)*height,0.25)
	eyes.rotation.z = bank*0.5

func animate_slime(dt):
	impulse += (-115*bounce-9*impulse)*dt
	bounce += impulse*dt
	size_factor = lerpf(size_factor,clampf(pow(amount/20.0,0.32),0.65,1.65),dt*7)
	var squash = clampf(1+bounce+0.045*sin(time*7),0.67,1.42)
	var height = squash*(0.8+0.2*size_factor)
	var desired = 3.35+3.2*log(maxf(1,amount/20.0))
	if mode=="pour":
		desired = 0.8
	tail_length = lerpf(tail_length,desired,1-exp(-dt*4))
	eyes.scale = Vector3(1,height,1)
	roll_wave(dt,height,squash)
	update_face(dt)
	animate_tide(dt)
	shadow.position = wave.position+Vector3(0,0.022,0.45)
	shadow.scale = Vector3(2.45*size_factor,0.018,3.2)
	for i in range(blobs.size()):
		var u = float(i)/(blobs.size()-1)
		var ripple = sin(roll+u*tail_length*2.4)
		var previous = wave.position.x if i==0 else trail[i-1]
		trail[i] = lerpf(trail[i],previous,1-exp(-dt*maxf(12,45*speed/tail_length)))
		var r = sqrt(1-u*0.97)
		var y = (1.22*exp(-u*tail_length*1.5)+0.38+0.22*ripple)*height
		var offset = clampf(trail[i]-wave.position.x,-u*tail_length,u*tail_length)
		blobs[i].position = Vector3(offset+0.13*u*ripple,0.42*y,tail_length*u+0.10*cos(roll+u*tail_length*2.4))
		blobs[i].scale = Vector3((2.18+0.16*ripple)*r*size_factor/sqrt(squash),y,maxf(1.9*r,tail_length/26.0))

func _process(delta):
	ad_clock -= delta
	if ad_clock<=0:
		ad_clock = 0.4
		refresh_ads()
	var dt = minf(delta,0.05)
	time += dt
	if mode=="run":
		run_step(dt)
	elif mode=="pour":
		pour_step(dt)
	if wave.visible:
		animate_slime(dt)
		animate_skin()
	animate_drops(dt)
	for i in range(index,mini(index+3,pickups.size())):
		move_hazard(i)
		var gem = pickups[i][0]
		gem.position.y = 0.85+0.12*sin(time*4+i)
		gem.rotation.y = 0.55*sin(time*3)
		if level>=4:
			gem.position.x = (1 if (level+i)%2==0 else -1)*(1.82+0.75*sin(distance*0.53+i))
	shake = move_toward(shake,0,dt*0.75)
	var zoom = smoothstep(0,1.6,pouring) if mode in ["pour","result"] and amount>0 else 0.0
	camera.position = Vector3(wave.position.x*0.13+shake*sin(time*75),9-zoom*1.3+shake*cos(time*69),9-distance-zoom*4)
	camera.fov = lerpf(camera.fov,65+speed*0.42-zoom*9,dt*5)
	value_label.position = camera.unproject_position(wave.position+Vector3(0,2.92,0))-Vector2(265,45)
