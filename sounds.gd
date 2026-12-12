extends Node

var players = []
var bank = {}
var cursor = 0
var clock = 0.0
var beat = 0
var muted = false

func _ready():
	for i in range(8):
		var p = AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	for key in ["pop","drop","chime","kick","bass","hat","splash"]:
		bank[key] = synth(key)

func synth(key):
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var data = PackedByteArray()
	data.resize(22050)
	var rng = RandomNumberGenerator.new()
	rng.seed = 42
	var foam = 0.0
	for i in range(11025):
		var t = float(i)/22050
		var phase = TAU*t
		foam = lerpf(foam,rng.randf_range(-1,1),0.22)
		var v = 0.0
		match key:
			"pop": v = sin(phase*(310+1200*t))*exp(-15*t)
			"drop": v = sin(phase*(220-230*t))*exp(-9*t)
			"chime": v = (sin(phase*660)+0.35*sin(phase*1324))*exp(-7*t)
			"kick": v = sin(phase*53+6*(1-exp(-80*t)))*exp(-17*t)
			"bass": v = (sin(phase*110)+0.25*sin(phase*220))*exp(-9*t)
			"hat": v = rng.randf_range(-1,1)*exp(-62*t)
			"splash": v = (foam*2+0.4*sin(phase*(160+390*t)))*exp(-7*t)
		data.encode_s16(i*2,int(clampf(v*minf(1,t*500)*(1-2*t),-1,1)*17000))
	wav.data = data
	return wav

func play(key,pitch=1.0,volume=-5.0):
	if muted:
		return
	var p = players[cursor]
	cursor = (cursor+1)%players.size()
	p.stream = bank[key]
	p.pitch_scale = pitch
	p.volume_db = volume
	p.play()

func groove(dt,speed):
	clock -= dt
	if clock > 0:
		return
	clock += 30.0/(92+speed*4)
	if beat%2 == 0:
		play("kick",1,-14)
		play("bass",[1,1.5,1.19,1.33][beat>>2],-16)
	else:
		play("hat",1,-22)
	if beat in [1,4,7,10,13]:
		play("chime",[0.5,0.75,0.595,0.667][beat>>2],-23)
	beat = (beat+1)%16
