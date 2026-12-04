extends RefCounted
## Original hand-designed room graphs; order of story objectives is explicit,
## while the geometry allows loops, alternate paths and optional rooms.
const DATA = [
	{
		"rooms":[
			[Vector2i(0,0),Vector2i(9,9),"Acampamento científico","O levantamento de Kareth precisa ser interrompido. Os pesquisadores guardam os instrumentos e preparam a retirada."],
			[Vector2i(0,-1),Vector2i(9,9),"Clareira da chuva","A tempestade de deterioração altera a rotina da fauna. Brek ordena que os cientistas permaneçam próximos."],
			[Vector2i(1,-1),Vector2i(9,7),"Posto de observação","Uma caixa de observação registra que os parasitas se deslocam em enxames quando a tempestade se aproxima."],
			[Vector2i(-1,-1),Vector2i(9,9),"Margem inundada","As raízes expostas e a água acumulada evidenciam a violência das chuvas de Kareth."],
			[Vector2i(1,0),Vector2i(7,9),"Bosque de pesquisa","Equipamentos abandonados pelos pesquisadores ainda emitem sinais de localização."],
			[Vector2i(0,-2),Vector2i(11,9),"Passagem das raízes","Darian abre a rota entre as árvores. Os parasitas continuam fugindo da tempestade."],
			[Vector2i(-1,-2),Vector2i(7,7),"Mirante rochoso","Um ponto de observação oferece um caminho de volta para a clareira, sem atravessar o centro da mata."],
			[Vector2i(1,-2),Vector2i(9,11),"Vale de Kareth","A instalação está mais próxima. O grupo precisa vencer o último foco de criaturas."],
			[Vector2i(1,-3),Vector2i(11,9),"Portal da instalação","As luzes de segurança da base surgem entre as árvores. A equipe aguarda a abertura do portão."],
			[Vector2i(0,-3),Vector2i(7,7),"Refúgio de emergência","Um abrigo de manutenção contém munição e material médico para equipes de campo."]
		],
		"links":[[0,1],[0,4],[4,2],[1,2],[1,3],[1,5],[3,6],[6,5],[5,7],[2,7],[7,8],[5,9],[9,8]],
		"objectives":[1,5,7,8],"optional":[2,3,4,6,9],"exit":8
	},
	{
		"rooms":[
			[Vector2i(0,0),Vector2i(9,9),"Acesso de Arken","A equipe deixa a base de superfície e penetra no complexo natural. A missão B exige interromper os ataques dos Skarvs."],
			[Vector2i(0,-1),Vector2i(9,9),"Fenda de entrada","Fendas e marcas nas rochas indicam atividade recente. Os juvenis ocupam as galerias superiores."],
			[Vector2i(-1,0),Vector2i(7,9),"Depósito de sondas","Uma sonda de Arken marca pequenas cavidades laterais. O túnel de volta continua acessível."],
			[Vector2i(-1,-1),Vector2i(9,9),"Galeria de cristais","As formações minerais escondem rotas secundárias; Sorin examina depósitos orgânicos sem tocar nas bolsas."],
			[Vector2i(1,-1),Vector2i(9,7),"Câmara de eclosão","Cascas vazias revelam que a colônia já produziu múltiplas gerações de Skarvs."],
			[Vector2i(-1,-2),Vector2i(11,9),"Berçário Skarv","Os juvenis concentram-se nesta câmara. Neris pede cautela: os adultos provavelmente estão próximos."],
			[Vector2i(0,-2),Vector2i(9,7),"Fosso mineral","A rocha contém passagens estreitas em ambas as direções. Um circuito contorna o berçário."],
			[Vector2i(1,-2),Vector2i(11,9),"Galeria dos adultos","Os Skarvs adultos alados defendem o caminho para a câmara profunda."],
			[Vector2i(1,-3),Vector2i(13,13),"Câmara da rainha","A rainha domina uma cavidade de escala colossal. A resistência da criatura ameaça a expedição inteira."],
			[Vector2i(0,-3),Vector2i(7,9),"Fenda de contenção","A equipe identifica um ponto protegido onde é possível guardar cargas e suprimentos."]
		],
		"links":[[0,1],[0,2],[2,3],[1,3],[1,4],[3,5],[1,6],[5,6],[6,7],[4,7],[7,8],[6,9],[9,8]],
		"objectives":[1,5,7,8],"optional":[2,3,4,6,9],"exit":8
	},
	{
		"rooms":[
			[Vector2i(0,0),Vector2i(11,9),"Escotilha de embarque","A equipe entra na embarcação desconhecida. Nada indica um tripulante ativo e os sensores sofrem interferência."],
			[Vector2i(1,0),Vector2i(9,9),"Hangar silencioso","O hangar possui uma escala incomum. Organismos fizeram deste compartimento um abrigo."],
			[Vector2i(1,-1),Vector2i(9,11),"Distribuição de carga","O corredor desemboca em compartimentos infestados. Galen ordena vistoria sistemática."],
			[Vector2i(0,-1),Vector2i(9,9),"Controle auxiliar","A arquitetura interna não coincide com os padrões de Saeryn; os terminais permanecem apagados."],
			[Vector2i(-1,-1),Vector2i(9,9),"Compartimento médico","Leitos e recipientes deteriorados são evidências de uma função anterior, mas não identificam os antigos ocupantes."],
			[Vector2i(-1,-2),Vector2i(11,9),"Contenção infestada","O ninho avança por dutos e anteparas. Há organismos suficientes para bloquear o acesso aos setores profundos."],
			[Vector2i(0,-2),Vector2i(9,9),"Engenharia isolada","O bloqueio interfere com as leituras eletrônicas. Neris e Toren anotam o padrão, sem resolver sua origem."],
			[Vector2i(1,-2),Vector2i(9,9),"Depósito de serviço","Fabricados muito antes da chegada da tripulação, objetos corroídos e estruturas quebradas ocupam a sala."],
			[Vector2i(0,-3),Vector2i(11,11),"Câmara da unidade antiga","Uma unidade de androide extremamente deteriorada repousa isolada. A procedência permanece desconhecida."],
			[Vector2i(1,-3),Vector2i(7,9),"Galeria de sensores","O sistema de monitoramento perdeu energia há muito tempo. O mapa interno é registrado para exploração posterior."]
		],
		"links":[[0,1],[0,3],[1,2],[2,3],[3,4],[4,5],[3,6],[5,6],[2,7],[6,7],[6,8],[7,9],[8,9]],
		"objectives":[1,2,5,8],"optional":[3,4,6,7,9],"exit":8
	}
]

## The original ten room IDs stay stable across updates so existing journals
## and discovered sectors remain valid. New sectors extend the same graph.
const EXTRA_POSITIONS = [Vector2i(-2,0),Vector2i(-2,-1),Vector2i(-2,-2),Vector2i(-2,-3),Vector2i(-1,-3),Vector2i(-1,-4),Vector2i(0,-4),Vector2i(1,-4),Vector2i(2,-4),Vector2i(2,-3),Vector2i(2,-2),Vector2i(2,-1),Vector2i(2,0),Vector2i(0,1)]
const EXTRA_NAMES = [
	["Trilha dos coletores","Bosque dos sinalizadores","Ravina dos troncos","Campo de deterioração","Passagem do riacho","Floresta submersa","Elevação das antenas","Linha de contenção","Posto avançado","Ponte de manutenção","Perímetro de Kareth","Viveiro abandonado","Pátio de transporte","Reserva de emergência"],
	["Túnel de prospecção","Falha dos Skarvs","Galeria das carapaças","Câmara de ressonância","Depósitos de casulos","Vazio mineral","Filão profundo","Câmara das marcas","Observatório subterrâneo","Passagem de basalto","Covil dos sentinelas","Túnel de incubação","Sala das sondas","Abrigo de superfície"],
	["Corredor de serviço","Dutos de ventilação","Arquivo desenergizado","Oficina infestada","Câmara de refrigeração","Alojamento vazio","Núcleo de distribuição","Passarela de inspeção","Compartimento sem identificação","Corredor de contenção","Câmara de ovos","Armazém pressurizado","Hangar secundário","Escotilha de emergência"]
]
const EXTRA_LOGS = [
	["Um coletor emite dados incompletos da chuva. As amostras devem ser recuperadas quando for seguro.","Os sinais de navegação ficam instáveis com a água. Brek recomenda manter a equipe reunida.","Marcas na vegetação sugerem que vários enxames passaram por aqui.","As áreas expostas são especialmente perigosas durante a tempestade.","O caminho foi aberto pela água; a equipe precisa verificar os dois lados.","O nível da água subiu desde a última medição.","Os sinalizadores da instalação ainda respondem ao comunicador.","A defesa da base é visível ao longe, mas os parasitas bloquearam a rota.","Materiais de campo foram abandonados perto dos postes.","A ponte oferece uma passagem alternativa para o perímetro.","Verificar o setor antes de levar os pesquisadores ao portão.","O viveiro não está mais em operação.","Uma rota secundária conecta as áreas de transporte.","A reserva pode ajudar as equipes durante a retirada."],
	["A rocha registra marcas de ferramentas de prospecção.","O movimento dos juvenis parece seguir as falhas na rocha.","Carapaças antigas indicam atividade prolongada.","O eco dificulta distinguir a aproximação das criaturas.","Sorin registra casulos sem tocar nos organismos.","Não há indicação de que a cavidade tenha sido visitada.","A expedição marca novas amostras minerais.","Marcas profundas mostram o tamanho dos organismos adultos.","Um ponto seguro permite observar a rede de galerias.","A passagem conecta setores antes vistos como isolados.","Os sentinelas protegem o movimento para o ninho.","Há sinais de eclosão recente.","Uma sonda perdeu contato com Arken.","O material de emergência é destinado às equipes de prospecção."],
	["A dimensão dos dutos não corresponde a padrões conhecidos.","Organismos atravessam a ventilação; os sensores detectam movimento.","As superfícies de registro não respondem à energia local.","A função anterior da oficina permanece incerta.","O compartimento não mantém a temperatura original.","Nenhum objeto permite identificar os antigos ocupantes.","Neris marca os circuitos inativos para análise posterior.","Um caminho alternativo acompanha o casco.","O grupo registra o setor sem concluir sua finalidade.","Anteparas limitam a visibilidade. Vigie os acessos.","Os organismos estabeleceram uma nova área de reprodução.","Os recipientes não podem ser identificados com segurança.","A área de carga amplia o mapa da embarcação.","A escotilha não responde aos comandos da equipe."]
]
const ROUTES = [[1,11,12,5,13,14,15,16,17,19,7,8],[1,11,12,5,13,14,15,16,17,19,7,8],[1,22,21,2,20,19,17,16,15,14,5,8]]
static func expanded(which: int) -> Dictionary:
	var design=DATA[which].duplicate(true)
	for i in EXTRA_POSITIONS.size():
		design.rooms.append([EXTRA_POSITIONS[i],Vector2i(9+2*int(i%3==0),9+2*int(i%4==0)),EXTRA_NAMES[which][i],EXTRA_LOGS[which][i]])
	# A peripheral ring with shortcuts to the original rooms. Every branch
	# remains traversable, even before its assigned primary objective.
	design.links.append_array([[10,11],[11,12],[12,13],[13,14],[14,15],[15,16],[16,17],[17,18],[18,19],[19,20],[20,21],[21,22],[0,23],[11,3 if which<2 else 4],[12,6 if which==0 else 5],[14,9 if which<2 else 8],[16,9 if which<2 else 8],[17,8 if which<2 else 9],[19,8 if which<2 else 9],[20,7],[21,2 if which==0 else (4 if which==1 else 2)],[22,4 if which==0 else 1],[10,0 if which==0 else (2 if which==1 else 0)]])
	design.objectives=ROUTES[which].duplicate()
	design.optional=[]
	for id in range(1,design.rooms.size()):
		if id not in design.objectives:design.optional.append(id)
	return design
