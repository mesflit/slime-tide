extends RefCounted

# 0 add, 1 subtract, 2 multiply, 3 floor divide. Empty slime stays empty.
static func apply(amount, op):
	if amount <= 0:
		return 0
	if op[0] == 0:
		return amount + op[1]
	if op[0] == 1:
		return maxi(0, amount - op[1])
	if op[0] == 2:
		return amount * op[1]
	return floori(float(amount) / op[1])

static func generate(level):
	var seed_value = 1 + (level % 2147483646)
	var rows = []
	var best = 20
	var count = mini(42, 22 + level - 1)
	for i in range(count):
		seed_value = seed_value * 48271 % 2147483647
		var a = [0, 4 + seed_value % 17]
		var b = [1, 3 + seed_value % 13]
		var mode = seed_value % 6
		if level >= 2 and mode == 0:
			b = [0, a[1] + 3]
		if level >= 2 and mode == 1 and best < 3500:
			b = [2, 2]
		if level >= 3 and mode == 2 and best > 24:
			a = [3, 2]
		if level >= 4 and mode == 3 and best > 30:
			a = [1, 16 + seed_value % 10]
		if level >= 5 and mode == 4 and best < 100:
			a = [0, best + seed_value % 9 - 4]
			b = [2, 2]
			if a[1] == best:
				a[1] += 1
		if seed_value % 7 < 3:
			rows.append([a,b])
		else:
			rows.append([b,a])
		best = maxi(apply(best,a), apply(best,b))
	var percent = mini(98, 64 + level * 3)
	return {"rows":rows, "goal":maxi(1, floori(best * percent / 100.0)), "best":best}
