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
	for lvl in [1,2,5,16,100,2001]:
		game.level = lvl
		game.start()
		for frame in range(2400):
			if game.mode=="result":
				break
			var j = game.index
			if j < game.gates.size():
				var pair = game.course.rows[j]
				var left = game.Course.apply(game.amount,pair[0])
				var right = game.Course.apply(game.amount,pair[1])
				game.destination = -0.48 if left>right else 0.48
			game._process(1.0/60)
		print(lvl," ",game.amount,"/",game.course.goal," ",game.mode," spill ",game.spill)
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
	game.queue_free()
	await process_frame
	await create_timer(0.6).timeout
	print("PASS")
	quit()
