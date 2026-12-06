extends Resource
## One byte per rock sample plus a separate 256-tone table per layer.
@export var index:Texture2D
@export var inks:Texture2D

func valid()->bool:
	return index and inks and index.get_size()==Vector2(448,648) and inks.get_size()==Vector2(256,3)

