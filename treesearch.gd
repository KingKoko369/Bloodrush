class_name TreeSearch

static func parent(node:Node,level:int):
	var value = node
	for i in level:
		value = value.get_parent()
	return value
