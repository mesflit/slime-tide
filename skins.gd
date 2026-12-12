extends RefCounted

const COST = [50,150,400,1000]
const RANK = ["Sade","Nadir","Destansı","Efsanevi","Kozmik"]
const ODDS = [[65,25,8,2,0],[0,60,28,10,2],[0,0,57,33,10],[0,0,0,60,40]]
const STYLE = ["Dalga","Kutup","Prizma","Mercan","Bulutsu","Kıvılcım","Gelgit","Şafak"]

static func quality(tier,roll):
	for rank in range(RANK.size()):
		roll -= ODDS[tier][rank]
		if roll < 0:
			return rank
	return -1

static func generate(tier,serial):
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var rank = quality(tier,rng.randi_range(0,99))
	var hue = fposmod(serial*0.61803398875+rng.randf(),1.0)
	return {"rank":rank,"hue":hue,"shift":rng.randf_range(0.08,0.46),
		"rate":rng.randf_range(0.75,1.65),"pattern":rng.randi_range(0,7)}

static func title(data,serial):
	return "%s • %s #%d" % [RANK[data.rank],STYLE[data.pattern],serial]
