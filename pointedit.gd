class_name PointEdit

static func flatten(vector:Vector3,axis:Vector3.Axis=Vector3.AXIS_Y) -> Vector2:
	match axis:
		Vector3.AXIS_X:
			return Vector2(vector.y, vector.z)
		Vector3.AXIS_Y:
			return Vector2(vector.x, vector.z)
		Vector3.AXIS_Z:
			return Vector2(vector.x, vector.y)
	push_error("Invalid axis to flatten, returned (0,0)")
	return Vector2(0,0)

static func expand(vector:Vector2,axis:Vector3.Axis=Vector3.AXIS_Y,value:float=0) -> Vector3:
	match axis:
		Vector3.AXIS_X:
			return Vector3(value,vector.x,vector.y)
		Vector3.AXIS_Y:
			return Vector3(vector.x,value,vector.y)
		Vector3.AXIS_Z:
			return Vector3(vector.x,vector.y,value)
	push_error("Invalid axis to flatten, returned (0,0,0)")
	return Vector3(0,0,0)

static func align(vector:Vector3,axis:Vector3.Axis=Vector3.AXIS_Y,value:float=0) -> Vector3:
	match axis:
		Vector3.AXIS_X:
			return Vector3(value, vector.y, vector.z)
		Vector3.AXIS_Y:
			return Vector3(vector.x, value, vector.z)
		Vector3.AXIS_Z:
			return Vector3(vector.x, vector.y, value)
	push_error("Invalid axis to flatten, returned (0,0,0)")
	return Vector3(0,0,0)
