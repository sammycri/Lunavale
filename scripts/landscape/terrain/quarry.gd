extends RefCounted
## Cliff geometry for both the displayed map and its navigation-only copies.
## Consecutive strips within a few pixels of one another share one body.
const Profile := preload("quarry_profile.gd")

static func append_bases(obstacles: Array[Rect2]) -> void:
	var i:=0
	while i<Profile.FRONT.size():
		var low:int=Profile.FRONT[i]
		var high:=low
		var end:=i+1
		while end<Profile.FRONT.size():
			var v:int=Profile.FRONT[end]
			if maxi(high,v)-mini(low,v)>6:break
			low=mini(low,v)
			high=maxi(high,v)
			end+=1
		if high>0:
			obstacles.append(Rect2(i*Profile.STEP,-24,(end-i)*Profile.STEP,high+24))
		i=end

static func recover(preferred:Vector2)->Vector2:
	if not preferred.is_finite():return preferred
	var i:=clampi(floori(preferred.x/Profile.STEP),0,Profile.FRONT.size()-1)
	var edge:int=Profile.FRONT[i]
	if i>0:edge=maxi(edge,Profile.FRONT[i-1])
	if i<Profile.FRONT.size()-1:edge=maxi(edge,Profile.FRONT[i+1])
	if edge<=0 or preferred.y>edge+9:return preferred
	var y:=edge+16
	# Legacy saves behind a mine facade return outside its trigger, where
	# the player can choose whether to go in. Do not prime an automatic
	# transition while recovering an obstructed position.
	if absf(preferred.x-1184)<92 or absf(preferred.x-1408)<87:
		y=maxi(y,308)
	return Vector2(preferred.x,y)
