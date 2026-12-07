## Вынесенная из вылазок добыча. Хранится на диске и переживает перезапуск игры.
class_name SaveData

static var path := "user://save.cfg"


static func stored_loot() -> int:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return 0
	return file.get_value("village", "loot", 0)


## Возвращает новый общий запас.
static func add_loot(amount: int) -> int:
	var total := stored_loot() + amount
	var file := ConfigFile.new()
	file.load(path)  # если файла ещё нет, начинаем с пустого
	file.set_value("village", "loot", total)
	var error := file.save(path)
	if error != OK:
		push_error("Не удалось сохранить добычу: %s" % error_string(error))
	return total
