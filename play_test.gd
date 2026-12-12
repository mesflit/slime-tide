extends SceneTree
func _initialize():
	call_deferred("simulate")

func simulate():
	if OS.get_environment("SLIME_TEST") != "1":
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var high = -INF
	var low = INF
	for step in range(120):
		game._process(1.0/60)
		var lip = game.crest.back().position
		assert(lip.is_finite() and lip.z<0)
		high = maxf(high,lip.y)
		low = minf(low,lip.y)
	assert(high-low>0.4)
	for lvl in [1,2,5,16,100,2001]:
		game.level = lvl
		game.start()
		var elapsed = 0.0
		for frame in range(5400):
			elapsed += 1.0/60
			if game.mode=="result":
				break
			var j = game.index
			if j < game.gates.size():
				var pair = game.course.rows[j]
				var left = game.Course.apply(game.amount,pair[0])
				var right = game.Course.apply(game.amount,pair[1])
				game.destination = -0.48 if left>right else 0.48
			game._process(1.0/60)
		print(lvl," ",elapsed," s ",game.amount,"/",game.course.goal," ",game.mode," spill ",game.spill)
		assert(game.mode=="result" and game.level==lvl+1 and game.pool.visible)
		await process_frame
	for diff in [-1,0,1,1000]:
		game.start()
		game.mode="pour"
		game.amount = game.course.goal+diff
		var lvl = game.level
		for frame in range(240):
			game._process(1.0/60)
		assert(game.pool.visible==(diff>0) and (game.level>lvl)==(diff>=0))
	game.level=8
	game.start()
	game.wave.position.x=game.pickups[0][1].position.x
	game.collect()
	assert(game.amount==16)
	game.start()
	game.wave.position.x=game.pickups[0][0].position.x
	game.collect()
	assert(game.amount==22 and game.bonus==1)
	for tier in range(4):
		var counts = [0,0,0,0,0]
		for roll in range(100):
			counts[game.Skins.quality(tier,roll)] += 1
		assert(counts==game.Skins.ODDS[tier])
	game.coins = 0
	game.shop()
	game.offer(0)
	game.craft(0)
	assert(game.collection.is_empty() and game.coins==0)
	game.coins = 1600
	game.owned = [0,3]
	for tier in range(4):
		game.offer(tier)
		game.craft(tier)
		game.craft(tier)
		assert(game.collection.size()==tier+1 and game.collection[tier].rank>=tier)
		await process_frame
	assert(game.coins==0 and game.skin==9)
	game.library()
	game.library(1)
	game.buy(3)
	assert(game.skin==3)
	game.equip(9)
	var old_name = game.skin_name(9)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	assert(game.skin==9 and game.skin_name(9)==old_name and game.owned==[0,3] and game.coins==0)
	print("SKINS PASS")
	game.queue_free()
	await process_frame
	await create_timer(0.6).timeout
	print("PASS")
	quit()
