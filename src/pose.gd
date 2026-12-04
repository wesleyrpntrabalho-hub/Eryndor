extends RefCounted
## Lightweight articulated animation rig. No gameplay timers, damage or
## navigation are changed here; all motion is applied to visual pivots only.

static func soldier_rig(root: Node3D) -> Dictionary:
	if root.has_meta("soldier_pose"):return root.get_meta("soldier_pose")
	var body=root.get_node_or_null("Body")
	if not body:return {}
	var r={"body":body,"head":body.get_node_or_null("Head"),"legs":[],"arms":[],"clock":0.0,"phase":0.0,"run":0.0,"dir":Vector3.FORWARD,"down":0.0,"kick":0.0,"hit":0.0,"action":"","action_clock":0.0,"action_length":0.0,"action_dir":Vector3.FORWARD}
	for side in ["L","R"]:
		var hip=body.get_node("Leg"+side)
		var knee=hip.get_node("Knee")
		r.legs.append({"hip":hip,"knee":knee,"ankle":knee.get_node("Ankle"),"origin":hip.position})
		var arm=body.get_node("Arm"+side)
		var elbow=arm.get_node("Elbow")
		var hand=elbow.get_node("Hand")
		r.arms.append({"arm":arm,"elbow":elbow,"hand":hand,"origin":arm.position,"upper":elbow.position,"lower":hand.position,"blade":hand.get_node_or_null("Blade")})
	var gun=body.get_node_or_null("Gun")
	r.gun=gun
	if gun:
		r.gun_base=gun.position
		r.mag=gun.get_node("Magazine");r.mag_base=r.mag.position;r.mag_rot=r.mag.rotation
		r.pump=gun.get_node_or_null("Pump")
		if r.pump:r.pump_base=r.pump.position
		r.grip_l=gun.get_node("GripL");r.grip_r=gun.get_node("GripR")
		r.weapon=int(gun.get_meta("weapon_kind",0))
	root.set_meta("soldier_pose",r)
	return r

# Two-bone IK, with an explicit bend direction and a clamped reachable goal.
# Returns the middle joint and reachable end in the parent's coordinate space.
static func chain(start: Vector3,goal: Vector3,a: float,b: float,pole: Vector3) -> Array:
	var d=goal-start
	var length=clampf(d.length(),absf(a-b)+.001,a+b-.001)
	var axis=d.normalized() if d.length_squared()>.000001 else Vector3.DOWN
	var bend=pole-axis*pole.dot(axis)
	if bend.length_squared()<.00001:
		bend=Vector3.RIGHT-axis*axis.x
	if bend.length_squared()<.00001:bend=Vector3.FORWARD+axis*axis.z
	bend=bend.normalized()
	var along=(a*a-b*b+length*length)/(2.0*length)
	var height=sqrt(maxf(0.0,a*a-along*along))
	return [start+axis*along+bend*height,start+axis*length]

static func align_bone(n: Node3D,rest: Vector3,target: Vector3,mix: float) -> void:
	if target.length_squared()<.000001:return
	var want=Quaternion(rest.normalized(),target.normalized())
	n.quaternion=n.quaternion.slerp(want,mix).normalized()

static func pose_leg(part: Dictionary,goal: Vector3,mix: float) -> void:
	var hip:Node3D=part.hip
	var knee:Node3D=part.knee
	var ankle:Node3D=part.ankle
	var start:Vector3=part.origin
	var points=chain(start,goal,.38,.37,Vector3(0,0,-1))
	align_bone(hip,Vector3.DOWN,points[0]-start,mix)
	align_bone(knee,Vector3.DOWN,hip.quaternion.inverse()*(points[1]-points[0]),mix)
	ankle.quaternion=ankle.quaternion.slerp((hip.quaternion*knee.quaternion).inverse(),mix).normalized()

static func pose_arm(part: Dictionary,goal: Vector3,side: float,mix: float,hand_yaw: float=0.0) -> void:
	var arm:Node3D=part.arm
	var elbow:Node3D=part.elbow
	var hand:Node3D=part.hand
	var upper:Vector3=part.upper
	var lower:Vector3=part.lower
	var start:Vector3=part.origin
	var points=chain(start,goal,upper.length(),lower.length(),Vector3(side*.82,-.9,.18))
	align_bone(arm,upper,points[0]-start,mix)
	align_bone(elbow,lower,arm.quaternion.inverse()*(points[1]-points[0]),mix)
	var rel=(arm.quaternion*elbow.quaternion).inverse()*Quaternion(Vector3.UP,hand_yaw)
	hand.quaternion=hand.quaternion.slerp(rel,mix).normalized()

static func trigger(root: Node3D,action: String,duration: float,target: Vector3=Vector3.FORWARD) -> void:
	var r=soldier_rig(root)
	if r.is_empty():return
	r.action=action;r.action_clock=0.0;r.action_length=maxf(.05,duration);r.action_dir=target

static func hit(root: Node3D) -> void:
	var r=soldier_rig(root)
	if not r.is_empty():r.hit=.27

static func kick(root: Node3D) -> void:
	var r=soldier_rig(root)
	if not r.is_empty() and r.gun:r.kick=1.0

static func prepare_fire(root: Node3D) -> void:
	var r=soldier_rig(root)
	if r.is_empty() or not r.gun:return
	# Raise to the accurate two-handed aim pose on a tap, before the ray uses
	# the real muzzle. Reloads continue to be governed by the original timer.
	var gun:Node3D=r.gun
	gun.position=r.gun_base+Vector3(0,0,float(r.kick)*.061)
	gun.rotation=Vector3(float(r.kick)*.065,0,0)
	pose_arm(r.arms[0],gun.transform*r.grip_l.position,-1,1.0)
	pose_arm(r.arms[1],gun.transform*r.grip_r.position,1,1.0)

static func soldier(root: Node3D,delta: float,velocity: Vector3=Vector3.ZERO,aiming: bool=false,reload_progress: float=-1.0,downed: bool=false,crouching: bool=false) -> void:
	var r=soldier_rig(root)
	if r.is_empty():return
	delta=clampf(delta,0.0,.1)
	var mix=1.0-exp(-delta*19.0)
	r.clock+=delta
	r.hit=maxf(0.0,float(r.hit)-delta)
	r.kick=maxf(0.0,float(r.kick)-delta*(5.6 if r.get("weapon",0)==1 else 8.5))
	if r.action!="":
		r.action_clock+=delta
		if r.action_clock>=r.action_length:r.action=""
	var p=clampf(float(r.action_clock)/maxf(.05,float(r.action_length)),0,1)
	var vel=Vector3(velocity.x,0,velocity.z).rotated(Vector3.UP,-root.rotation.y)
	var speed=vel.length()
	var run=clampf(speed/5.5,0.0,1.0)
	r.run=lerpf(float(r.run),run,1.0-exp(-delta*12.0))
	if speed>.08:r.dir=r.dir.lerp(vel.normalized(),1.0-exp(-delta*14.0))
	r.phase=fposmod(float(r.phase)+delta*TAU*maxf(speed,.4)/2.35,TAU) if r.run>.025 else r.phase
	r.down=move_toward(float(r.down),1.0 if downed else 0.0,delta*(2.5 if downed else 2.8))
	var down=float(r.down)
	var support=r.action=="support" or r.action=="rescue" or r.action=="order"
	var swing=r.action=="melee"
	var body:Node3D=r.body
	var gait=float(r.run)*(1.0-down)
	var bob=-.026-(.030+.025*absf(sin(r.phase)))*gait+.008*sin(r.clock*3.1)
	if crouching and not downed:bob-=.22
	var bend=.11*gait*(.35 if aiming else 1.0)
	var lean=Vector3(-bend*r.dir.z,0,-bend*r.dir.x*.65)
	if support and r.action=="rescue":bob-=sin(PI*p)*.15;lean.x-=sin(PI*p)*.22
	lean.z+=sin(float(r.hit)*30.0)*float(r.hit)*.38
	lean.x+=sin(float(r.hit)*29.0)*float(r.hit)*.35
	body.position.y=lerpf(bob,.28,down)
	body.rotation=Vector3(lean.x*(1.0-down),0,lerpf(lean.z,PI*.48,down))
	for i in range(2):
		var limb:Dictionary=r.legs[i]
		var angle=float(r.phase)+float(i)*PI
		var stride=cos(angle)*.31*gait
		var lift=maxf(0.0,-sin(angle))*.19*gait
		var leg_dir:Vector3=r.dir
		leg_dir.x*=.72
		var local_height=lerpf(-.75-bob+lift,-.57,down)
		var goal:Vector3=limb.origin+leg_dir*stride+Vector3(0,local_height,0)
		goal.z+=down*(.15 if i==0 else -.05)
		pose_leg(limb,goal,maxf(.20,mix))
	if r.head:
		var head:Node3D=r.head
		head.rotation.y=lerpf(head.rotation.y,.10*sin(r.clock*1.35)*(1.0-gait)*(0.0 if aiming else 1.0),mix)
		head.rotation.x=lerpf(head.rotation.x,-lean.x*.55-sin(float(r.hit)*22.0)*float(r.hit)*.17,mix)
	var gun:Node3D=r.gun
	var goal_l:Vector3
	var goal_r:Vector3
	var hand_yaw=0.0
	if gun:
		var reload=clampf(reload_progress,0.0,1.0) if reload_progress>=0.0 else 0.0
		var weight=sin(PI*reload) if reload_progress>=0.0 else 0.0
		var ready=1.0 if aiming or r.kick>.05 else .38
		var lower=(1.0-ready)*.14
		gun.position=r.gun_base+Vector3(.0,-lower*.18+.055*weight,float(r.kick)*.061+.04*weight)
		gun.rotation=Vector3(-lower+.25*weight+float(r.kick)*.065,.13*weight,-.15*weight)
		if down>.0:
			gun.rotation.x=lerpf(gun.rotation.x,-.25,down)
			gun.rotation.z=lerpf(gun.rotation.z,-.32,down)
		var mag:Node3D=r.mag
		mag.position=r.mag_base
		mag.rotation=r.mag_rot;mag.visible=true
		if r.get("pump"):
			r.pump.position=r.pump_base+Vector3(0,0,.17*sin(PI*clampf(float(r.kick)*1.15,0,1)))
		goal_l=gun.transform*r.grip_l.position
		goal_r=gun.transform*r.grip_r.position
		if reload_progress>=0.0:
			if int(r.weapon)!=1:
				var extract=smoothstep(.10,.37,reload)*(1.0-smoothstep(.59,.88,reload))
				mag.position.y-=.21*extract
				mag.rotation.x+=.24*extract
				mag.visible=not (reload>.39 and reload<.55)
				var access=smoothstep(.04,.20,reload)*(1.0-smoothstep(.84,.98,reload))
				var grip=gun.transform*(mag.position+Vector3(-.04,-.025,.015))
				var pocket=Vector3(-.24,.96,-.12)
				grip=grip.lerp(pocket,smoothstep(.25,.43,reload)*(1.0-smoothstep(.53,.72,reload)))
				goal_l=goal_l.lerp(grip,access)
			else:
				var shell=sin(reload*TAU*2.0)*.5+.5
				var load=gun.transform*Vector3(-.10,-.085,-.18)
				goal_l=goal_l.lerp(load.lerp(Vector3(-.23,.93,-.16),shell),weight)
		if swing and reload_progress<0.0 and down<.4:
			var act=smoothstep(0.0,.55,p)
			var arc=Vector3(lerpf(.63,-.23,act),1.19,-.20-.35*sin(PI*act))
			var w=1.0-smoothstep(.66,1.0,p)
			goal_r=goal_r.lerp(arc,w)
			hand_yaw=lerpf(-1.16,.85,act)*w
			gun.rotation.x-=.23*w
		elif r.action=="grenade" and reload_progress<0.0 and down<.4:
			var throw_w=1.0-smoothstep(.62,1.0,p)
			var arc=Vector3(.37,1.45+.38*sin(PI*p),lerpf(.20,-.57,smoothstep(.12,.65,p)))
			goal_r=goal_r.lerp(arc,throw_w)
			gun.rotation.x-=.27*throw_w
		elif support and down<.4:
			var support_w=sin(PI*p)
			goal_r=goal_r.lerp(Vector3(.18,1.35,-.26) if r.action=="order" else Vector3(.15,.96,-.50),support_w)
	else:
		var swing_l=sin(r.phase)*.23*gait
		var swing_r=-swing_l
		goal_l=r.arms[0].origin+Vector3(.02,-.54,.08+swing_l)
		goal_r=r.arms[1].origin+Vector3(-.02,-.54,.08+swing_r)
		if support:
			var w=sin(PI*p)
			goal_l=goal_l.lerp(Vector3(-.19,1.06,-.47),w)
			goal_r=goal_r.lerp(Vector3(.19,1.12,-.44),w)
	goal_l=goal_l.lerp(Vector3(-.37,.94,-.24),down)
	goal_r=goal_r.lerp(Vector3(.37,.94,-.20),down)
	pose_arm(r.arms[0],goal_l,-1.0,maxf(mix,.25))
	pose_arm(r.arms[1],goal_r,1.0,maxf(mix,.25),hand_yaw)
	if r.arms[1].blade:r.arms[1].blade.visible=swing and reload_progress<0.0 and down<.4 and p<.83

static func alien_rig(root: Node3D) -> Dictionary:
	if root.has_meta("alien_pose"):return root.get_meta("alien_pose")
	var b=root.get_node("Body")
	var r={"body":b,"legs":[],"jaw_l":b.get_node("JawL"),"jaw_r":b.get_node("JawR"),"wing_l":b.get_node_or_null("WingL"),"wing_r":b.get_node_or_null("WingR"),"crest_l":b.get_node_or_null("CrestL"),"crest_r":b.get_node_or_null("CrestR"),"phase":0.0,"clock":0.0}
	for side in ["L","R"]:
		for i in range(3):
			var leg=b.get_node("Limb%s%d"%[side,i])
			r.legs.append({"hip":leg,"joint":leg.get_node("Joint"),"side":-1.0 if side=="L" else 1.0,"idx":i})
	root.set_meta("alien_pose",r)
	return r

static func alien(root: Node3D,kind: int,delta: float,state: String,speed: float,hit_time: float,phase_offset: float=0.0) -> void:
	var r=alien_rig(root)
	var b:Node3D=r.body
	var mix=1.0-exp(-delta*14.0)
	r.clock+=delta
	r.phase=fposmod(float(r.phase)+delta*TAU*speed/(2.2 if kind==3 else 1.23),TAU)
	var pace=clampf(speed/4.0,0.0,1.0)
	var windup=state=="windup"
	var strike=state=="strike"
	var recover=state=="recover"
	var fly=kind==0
	var phase=float(r.phase)+phase_offset
	var pitch=-.17 if windup else (.18 if strike else (-.045 if recover else .0))
	var height=.38+sin(r.clock*7+phase_offset)*.15 if fly else (.015+sin(phase*2.0)*.042*pace)
	if windup:height-=.075
	if strike:height+=.13 if not fly else -.17
	b.position.y=lerpf(b.position.y,height,mix)
	b.rotation.x=lerpf(b.rotation.x,pitch,mix)
	b.rotation.z=lerpf(b.rotation.z,sin(hit_time*30.0)*hit_time*.65 if kind!=3 else 0.0,mix)
	b.scale.y=lerpf(b.scale.y,.91 if windup else (1.06 if strike or hit_time>0 else 1.0),mix)
	for v in r.legs:
		var side=float(v.side)
		var offset=float(v.idx)*PI+(PI if side>0 else 0.0)
		var theta=phase+offset
		var z=sin(theta)*.29*pace
		var lift=maxf(0.0,cos(theta))*.22*pace
		if fly:z=sin(r.clock*8+offset)*.09;lift=.25
		if windup:z=-.13;lift=.12
		if strike:z=.29;lift=.03
		v.hip.rotation.y=lerpf(v.hip.rotation.y,side*z,mix)
		v.hip.rotation.z=lerpf(v.hip.rotation.z,side*lift,mix)
		v.joint.rotation.z=lerpf(v.joint.rotation.z,-side*(lift*1.5+.12*pace),mix)
		v.joint.rotation.x=lerpf(v.joint.rotation.x,-sin(theta)*.12*pace,mix)
	var jaw_open=.48 if windup else (.02 if strike else (.13+.06*sin(r.clock*5+phase_offset)))
	r.jaw_l.rotation.y=lerpf(r.jaw_l.rotation.y,jaw_open,mix)
	r.jaw_r.rotation.y=lerpf(r.jaw_r.rotation.y,-jaw_open,mix)
	if r.crest_l:r.crest_l.rotation.y=lerpf(r.crest_l.rotation.y,jaw_open*.6,mix)
	if r.crest_r:r.crest_r.rotation.y=lerpf(r.crest_r.rotation.y,-jaw_open*.6,mix)
	if r.wing_l:
		var wings=sin(r.clock*(28.0 if fly else 6.0)+phase_offset)*(.64 if fly else .16)
		if windup:wings+=.24
		r.wing_l.rotation.z=wings+.11
		r.wing_r.rotation.z=-wings-.11

static func alien_collapse(root: Node3D,progress: float) -> void:
	var r=alien_rig(root)
	var b:Node3D=r.body
	var p=smoothstep(0.0,1.0,progress)
	b.position.y=lerpf(b.position.y,-.27,p*.23)
	b.rotation.z=lerpf(b.rotation.z,1.10,p*.30)
	b.rotation.x=lerpf(b.rotation.x,.27,p*.26)
	for leg in r.legs:
		var s=float(leg.side)
		leg.hip.rotation.z=lerpf(leg.hip.rotation.z,-s*.32,p*.30)
		leg.hip.rotation.y=lerpf(leg.hip.rotation.y,s*.32,p*.25)
		leg.joint.rotation.z=lerpf(leg.joint.rotation.z,s*.72,p*.35)
	r.jaw_l.rotation.y=lerpf(r.jaw_l.rotation.y,.13,p*.27)
	r.jaw_r.rotation.y=lerpf(r.jaw_r.rotation.y,-.13,p*.27)
	if r.wing_l:
		r.wing_l.rotation.z=lerpf(r.wing_l.rotation.z,-.4,p*.25)
		r.wing_r.rotation.z=lerpf(r.wing_r.rotation.z,.4,p*.25)
