extends GutTest
## Counting, unlocking, rewards and the profile step that holds them.


func test_every_achievement_is_complete_and_unique() -> void:
	var seen: Dictionary = {}
	for data: AchievementData in AchievementTracker.all():
		assert_false(seen.has(data.id), String(data.id))
		seen[data.id] = true
		assert_false(data.title.is_empty() or data.stat.is_empty(), String(data.id))
		assert_gt(data.goal, 0)
	assert_gt(seen.size(), 55)


func test_reaching_a_goal_unlocks_once_with_its_reward() -> void:
	var profile: Dictionary = ProfileMigrations.new_profile()
	var tracker: AchievementTracker = AchievementTracker.new(profile)
	var got: Array[StringName] = []
	tracker.unlocked.connect(func(data: AchievementData) -> void: got.append(data.id))
	tracker.best(&"best_round", 25)
	tracker.best(&"best_round", 30)
	assert_eq(got.count(&"long_night"), 1)
	assert_true(got.has(&"first_shift"))
	var cosmetics: Array = profile["unlocked_cosmetics"]
	assert_true(cosmetics.has("card_long_night"))


func test_a_cleared_run_counts_for_its_mode() -> void:
	var tracker: AchievementTracker = AchievementTracker.new(ProfileMigrations.new_profile())
	var summary: RunSummary = RunSummary.new()
	summary.mode_id = &"boss_rush"
	summary.cleared = true
	summary.pure = true
	tracker.apply_run(summary)
	assert_true(tracker.is_unlocked(&"gauntlet"))
	assert_true(tracker.is_unlocked(&"purist"))


func test_a_version_three_profile_gains_the_new_fields() -> void:
	var old: Dictionary = {"schema_version": 3.0, "unlocked_cosmetics": []}
	var migrated: Dictionary = ProfileMigrations.migrate(old)
	assert_true(migrated.has("achievements"))
	assert_true(migrated.has("feats"))
