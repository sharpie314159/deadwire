class_name MealPanel
extends ProgressPanel
## The food stands: one small, free buff for the next mission only.


func refresh() -> void:
	var chosen: String = ProgressionService.profile.get("meal", "")
	header.text = "FOOD COURT"
	list_title.text = "ONE DISH, FOR THE NEXT MISSION"
	clear(list)
	for dish: String in Meals.DISHES:
		var entry: Array = Meals.DISHES[dish]
		button(list, "%s %s — %s" % ["[*]" if chosen == dish else "[ ]", entry[0], entry[1]],
				func() -> void:
			ProgressionService.profile["meal"] = dish
			redraw())
	detail.text = "Free. Skipped in the Pure ruleset."
