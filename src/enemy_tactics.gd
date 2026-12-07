extends RefCounted
## Roles vary the established creatures without changing species, encounters or lore.
const NAMES={"flanker":"FLANQUEADOR","guard":"GUARDIÃO","spitter":"CUSPIDOR","corrosive":"CORROSIVO"}
const COLORS={"flanker":Color("#d6a16d"),"guard":Color("#c5c4b8"),"spitter":Color("#a5db7e"),"corrosive":Color("#d5eb60")}

static func role_for(kind: int,index: int,round_id: int,depth: int,elite: bool) -> String:
	if kind==3:return "queen"
	if kind==2:return "guard"
	if kind==4:
		if depth>=2 and index%5==2:return "corrosive"
		if elite or (round_id>=2 and index%4==1):return "spitter"
	if (kind==0 or kind==1 or kind==4) and index%3==1:return "flanker"
	return "hunter"

static func shot_factor(role: String,local_hit: Vector3) -> float:
	if role!="guard":return 1.0
	if local_hit.z<-.20:return .65
	if local_hit.z>.40:return 1.22
	return 1.0

static func queen_attack(index: int) -> String:
	return ["charge","sweep","stomp"][index%3]

static func in_sector(origin: Vector3,dir: Vector3,at: Vector3,radius: float,cos_half: float) -> bool:
	var offset=at-origin
	offset.y=0
	return offset.length()<=radius and (offset.length_squared()<.01 or offset.normalized().dot(dir)>=cos_half)
