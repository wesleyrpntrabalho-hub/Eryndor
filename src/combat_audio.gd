extends Node
# Original short layered PCM effects and seamless biome beds. Voice pool avoids
# cutting off reports on rapid fire; distance and obstruction attenuate allies.
const RATE=22050
const VOICE_LIMIT=14
static var cache: Dictionary={}
static var beds: Array[AudioStreamWAV]=[]
var voices: Array[AudioStreamPlayer]=[]
var ambient: AudioStreamPlayer
var random=RandomNumberGenerator.new()
var next_voice=0
var enabled=true
var stage=-1

func _ready() -> void:
	random.seed=81629
	if cache.is_empty():build_catalog()
	for i in VOICE_LIMIT:
		var voice=AudioStreamPlayer.new()
		add_child(voice);voices.append(voice)
	ambient=AudioStreamPlayer.new();ambient.volume_db=-18.0
	add_child(ambient)

static func sample_bytes(samples: PackedFloat32Array,loop: bool=false) -> AudioStreamWAV:
	var data=PackedByteArray();data.resize(samples.size()*2)
	for i in samples.size():
		data.encode_s16(i*2,int(clampf(samples[i],-1,1)*30000))
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS;stream.mix_rate=RATE;stream.data=data
	if loop:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_begin=0;stream.loop_end=samples.size()
	return stream

static func build_catalog() -> void:
	var r=RandomNumberGenerator.new();r.seed=9301
	# [seconds, pitch, low thump, bright crack, metallic tail]
	var specs={"shot":[.31,105.,.68,.81,.25],"shotgun":[.46,70.,.93,.85,.20],"smg":[.22,155.,.43,.72,.22],"carbine":[.38,92.,.9,.92,.31],
		"blast":[1.25,45.,1.0,.80,.15],"metal":[.23,790.,.12,.65,.85],"flesh":[.17,105.,.38,.43,.06],"armor":[.20,320.,.28,.53,.54],
		"reload":[.38,740.,.05,.30,.71],"blade":[.28,225.,.21,.33,.58],"hit":[.24,65.,.58,.35,.05],"creature":[.64,142.,.63,.28,.12],
		"queen":[1.12,57.,.76,.32,.17],"acid":[.37,214.,.22,.55,.14],"foot":[.14,92.,.31,.18,.13],"confirm":[.11,1060.,.04,.01,.21]}
	for key in specs:
		var spec:Array=specs[key];var samples=PackedFloat32Array();samples.resize(int(float(spec[0])*RATE))
		var low=0.0;var echo=0.0
		for i in samples.size():
			var t=float(i)/RATE;var u=t/float(spec[0])
			var white=r.randf_range(-1,1)
			low=lerpf(low,white,.075)
			var hi=white-low
			var f=float(spec[1])
			var thump=sin(TAU*f*(t-.36*t*t))*.58+low*1.3
			var crack=hi*exp(-t*62.0)+white*.23*exp(-t*12.0)
			var ring=sin(TAU*f*2.13*t)+.43*sin(TAU*f*3.71*t)
			var value=thump*float(spec[2])*exp(-u*7.0)+crack*float(spec[3])+ring*.18*float(spec[4])*exp(-u*5)
			if key in ["shot","shotgun","smg","carbine","blast"]:
				var delay=int(.065*RATE)
				if i>delay:echo=float(samples[i-delay])*.17
				value+=echo+low*.33*exp(-u*3.0)
			elif key=="reload":
				var a=exp(-absf(t-.045)*88.0)+exp(-absf(t-.20)*70.0)+exp(-absf(t-.31)*100.0)
				value=(hi*.43+ring*.20)*a
			elif key in ["creature","queen"]:
				var wobble=.70+.30*sin(TAU*8.0*t)
				value=(sin(TAU*(f*t+f*.57*t*t))*.52+sin(TAU*f*2.09*t)*.23+low*.9)*wobble*sin(PI*u)
			elif key=="acid":
				value=(low*2.1+hi*.22)*exp(-u*4.0)*(.7+.3*sin(TAU*29.0*t))
			elif key=="flesh":
				value=(low*1.8+hi*.26+sin(TAU*f*t)*.26)*exp(-u*6.0)
			var fade=minf(1.0,t*900.0)*minf(1.0,(1.0-u)*35.0)
			samples[i]=tanh(value*.84)*fade
		cache[key]=sample_bytes(samples)
	# Periodic layers and a crossfaded noise seam, with deliberately distinct
	# weather, cavern resonance and low machinery sounds.
	for which in 3:
		var duration=6.0;var count=int(duration*RATE)
		var samples=PackedFloat32Array();samples.resize(count)
		var smooth=0.0
		for i in count:
			var t=float(i)/RATE;var u=t/duration;var white=r.randf_range(-1,1)
			smooth=lerpf(smooth,white,.012 if which!=0 else .09)
			var pulse=.65+.35*sin(TAU*u*2.0)
			var hum=sin(TAU*[29.0,37.0,49.0][which]*t)*.23+sin(TAU*[43.0,51.0,73.0][which]*t)*.09
			var value=(smooth*1.3+white*.25)*pulse*.8+hum*.4 if which==0 else smooth*.83*pulse+hum*(.65 if which==1 else 1.1)+white*.045
			samples[i]=value*.55
		var cross=int(.20*RATE)
		for i in cross:
			var blend=float(i)/cross
			var tail=count-cross+i
			samples[tail]=lerpf(samples[tail],samples[i],blend)
		# Copy the tail's final sample to the first few points smoothly.
		var edge=samples[count-1]
		for i in 80:samples[i]=lerpf(edge,samples[i],float(i)/80.0)
		beds.append(sample_bytes(samples,true))

func set_scene(which: int,sound: bool) -> void:
	enabled=sound;stage=which
	for v in voices:v.stop()
	ambient.stop()
	if which>=0 and sound:
		ambient.stream=beds[which];ambient.play()

func sync(sound: bool,playing: bool) -> void:
	enabled=sound
	if not sound:
		for v in voices:
			if v.playing:v.stop()
		if ambient.playing:ambient.stop()
	elif stage>=0 and not ambient.playing:
		ambient.stream=beds[stage];ambient.play()
	if ambient.playing:ambient.stream_paused=not playing

func play(which: String,volume: float=-13.0,spatial_distance: float=0.0,occluded: bool=false) -> void:
	if not enabled or not cache.has(which):return
	if spatial_distance>29:return
	var choice=-1
	for i in voices.size():
		var j=(next_voice+i)%voices.size()
		if not voices[j].playing:choice=j;break
	if choice<0:
		# Low-priority distant fire and impacts do not steal nearby voices.
		if volume<-20 or spatial_distance>9:return
		choice=next_voice
	next_voice=(choice+1)%voices.size()
	var voice=voices[choice];voice.stop()
	voice.stream=cache[which]
	voice.volume_db=volume-20.0*log(1.0+spatial_distance*.16)/log(10.0)-(7.0 if occluded else 0.0)
	voice.pitch_scale=random.randf_range(.92,1.08) if which!="confirm" else 1.0
	voice.play()
