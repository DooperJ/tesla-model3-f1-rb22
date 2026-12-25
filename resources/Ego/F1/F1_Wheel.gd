extends Spatial
# The vehicle script instances this one scene in all four wheel sockets.
# Real RB22: open bowl hub in front, louvred cover disc at the rear.
func _ready():
	var socket = get_parent()
	if socket == null:
		return
	var rear = "LR" in socket.name or "RR" in socket.name
	$HubFront.visible = not rear
	$HubRear.visible = rear
