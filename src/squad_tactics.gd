extends RefCounted
## Original Eryndor squad roles. These are field procedures, not new lore.
const AUTO="auto"
const FOLLOW="follow"
const HOLD="hold"
const FOCUS="focus"
const GUARD="guard"
const SUPPORT="support"
const ORDERS={
	AUTO:"ORDEM GERAL",FOLLOW:"SEGUIR",HOLD:"MANTER POSIÇÃO",FOCUS:"FOCAR ALVO",GUARD:"ESCOLTAR",SUPPORT:"APOIAR DARIAN"
}
const SKILLS={
	1:{"title":"FOGO DE SUPRESSÃO","desc":"Por 5 s, Brek dispara em cadência maior. Tiros dificultam o avanço de criaturas comuns.","cooldown":35.0},
	2:{"title":"COBERTURA TÁTICA","desc":"Por 6 s, Galen coordena a reação defensiva. Aliados e Darian a até 5 m recebem menos dano.","cooldown":42.0},
	3:{"title":"SUPORTE DE CAMPO","desc":"Neris restaura blindagem ou transfere munição de emergência, quando estiver próxima.","cooldown":32.0},
	4:{"title":"ESTABILIZAÇÃO","desc":"Sorin atende um ferido ou reanima um aliado abatido. Ferimentos narrativos não são reversíveis.","cooldown":28.0}
}
static func choices(id: int) -> Array:
	return [AUTO,FOLLOW,HOLD,FOCUS,GUARD] if id<=2 else [AUTO,FOLLOW,HOLD,SUPPORT]
static func effective(own: String,global_order: int) -> String:
	if own!=AUTO:return own
	return [FOLLOW,HOLD,FOCUS][clampi(global_order,0,2)]
