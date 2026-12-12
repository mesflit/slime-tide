extends SceneTree
const Course = preload("res://course.gd")
func _init():
	for level in range(1,10001):
		var c = Course.generate(level)
		var amount = 20
		for pair in c.rows:
			amount = maxi(Course.apply(amount,pair[0]), Course.apply(amount,pair[1]))
		if amount < c.goal or amount != c.best or c.goal <= 0:
			quit(1)
			return
	print("10000 levels passed")
	quit()
