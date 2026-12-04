extends RefCounted
## Original field conversations for Book I. Room observations reveal no
## future plot events; campaign milestones trigger only after a sector is won.
## All transcripts remain available in the mission journal.
const ARRIVAL = [
	{
		0:[["BREK","A base mandou interromper a coleta. Organize a saída, Darian."],["DARIAN","Cientistas no meio da formação. Ninguém fica para trás."]],
		1:[["SORIN","Os parasitas estão deixando a mata. A chuva está alterando o comportamento deles."],["BREK","Então não vamos acompanhar o enxame. Abriremos outra rota."]],
		11:[["NERIS","Os sinalizadores estão falhando com a água. Vou manter o canal de retorno aberto."],["DARIAN","Confie no mapa, não só no sinal."]],
		12:[["BREK","Marcas recentes nos troncos. Os enxames cruzaram esta ravina."],["SORIN","Não estão caçando por território. Estão tentando escapar."]],
		5:[["DARIAN","As raízes estreitam a passagem. Vamos por partes."],["BREK","Eu seguro a retaguarda. Leve os pesquisadores adiante."]],
		13:[["NERIS","A chuva de deterioração está mais intensa. Não podemos esperar aqui."],["DARIAN","Movimento contínuo. Protejam os equipamentos essenciais."]],
		14:[["SORIN","O riacho mudou de volume desde o levantamento."],["BREK","Mantenham distância das margens. Sigam o marcador."]],
		15:[["NERIS","Esta passagem está quase submersa."],["DARIAN","Contorne os pontos fechados e não perca a equipe de vista."]],
		16:[["BREK","Reconheço aquelas antenas. A instalação ainda recebe nossos sinais."],["NERIS","Vou registrar a última posição confirmada."]],
		17:[["DARIAN","A linha de contenção está à vista. Ainda há movimento na mata."],["BREK","Não baixem as armas antes do portão."]],
		19:[["NERIS","A infraestrutura de manutenção pode nos oferecer um caminho alternativo."],["DARIAN","Sem separar o grupo. Primeiro, limpamos o setor."]],
		7:[["SORIN","O equipamento de coleta pode ser substituído. A vida de vocês, não."],["DARIAN","Só recolham o que for seguro. A base está próxima."]],
		8:[["BASE KARETH","Equipe de escolta, confirmação de chegada pendente. Prossigam ao acesso protegido."],["BREK","Recebido. Vamos terminar a retirada."]]
	},
	{
		0:[["GALEN","Arken precisa que eliminemos a origem dos ataques, não apenas os exemplares da entrada."],["DARIAN","Entramos, localizamos a colônia e protegemos Neris e Sorin."]],
		1:[["SORIN","As marcas nas paredes indicam atividade recente. Juvenis, provavelmente."],["GALEN","Registre o que puder, sem tocar nos organismos."]],
		11:[["BREK","O eco nesta falha engana a direção do som."],["DARIAN","Olhos nas entradas laterais. Fiquem perto."]],
		12:[["SORIN","Carapaças abandonadas, de tamanhos diferentes. A colônia não é recente."],["NERIS","Vou marcar a posição para compararmos com as próximas galerias."]],
		5:[["GALEN","O berçário confirma o que Arken temia. A infestação continua adiante."],["BREK","Não deixem que os juvenis nos cerquem."]],
		13:[["NERIS","O relevo amplifica o ruído. Nossa comunicação precisa ser curta."],["DARIAN","Confirmem cada mudança de direção."]],
		14:[["SORIN","Há casulos em vários estágios. Precisamos observar sem quebrá-los."],["GALEN","A prioridade continua a mesma: chegar à origem."]],
		15:[["BREK","Não há sinal de equipe anterior neste trecho."],["DARIAN","Então ninguém conhece o caminho melhor que nosso mapa."]],
		16:[["NERIS","A leitura mineral fica mais irregular aqui."],["SORIN","Vamos documentar sem nos afastar da formação."]],
		17:[["GALEN","As marcas desta câmara são maiores. Preparem-se para criaturas adultas."],["BREK","Posições defensivas. Não atravessem disparos."]],
		19:[["DARIAN","A passagem de basalto oferece uma rota de contorno."],["GALEN","Marquem um retorno seguro antes de seguir."]],
		7:[["SORIN","Os adultos alados não compartilham as limitações dos juvenis."],["DARIAN","Mantenham espaço para esquivar das investidas."]],
		8:[["GALEN","A câmara profunda está adiante. O tamanho deste ninho foge das estimativas."],["NERIS","Estou mantendo os registros e as ferramentas de contenção prontas."]]
	},
	{
		0:[["TOREN · RÁDIO","A interferência continua. A embarcação não responde aos nossos sinais."],["GALEN","Registrem o trajeto. Não presumam que ela esteja vazia."]],
		1:[["DARIAN","Esse hangar foi construído numa escala diferente da nossa."],["BREK","E agora serve de abrigo a alguma coisa. Tem movimento adiante."]],
		22:[["NERIS","Nem o desenho dos encaixes corresponde aos padrões de Saeryn."],["GALEN","Registre a arquitetura. Ainda não atribua origem."]],
		21:[["BREK","As criaturas passaram a ocupar os compartimentos de carga."],["DARIAN","Vamos manter os corredores de retorno desimpedidos."]],
		2:[["NERIS","Os painéis estão deteriorados. Não encontramos um controle reconhecível."],["TOREN · RÁDIO","Continuem transmitindo coordenadas locais."]],
		20:[["SORIN","A reprodução parece ter ocorrido aqui depois que o compartimento perdeu atividade."],["GALEN","Registre somente o que consegue observar."]],
		19:[["BREK","Estas anteparas dividem as linhas de visão. Cobertura à frente."],["DARIAN","Eu avanço quando conseguirmos abrir uma passagem."]],
		17:[["NERIS","A passarela oferece outra rota pelo casco."],["GALEN","Marque no mapa. Pode ser nossa saída alternativa."]],
		16:[["NERIS","O padrão das conexões permanece indecifrável."],["TOREN · RÁDIO","Sem tentar alimentar o sistema de energia desconhecido."]],
		15:[["SORIN","Este espaço tem marcas de uso anterior, mas não identifica seus ocupantes."],["BREK","Nenhuma resposta. Continuamos em formação."]],
		14:[["DARIAN","Há sinais de deterioração por toda parte."],["GALEN","Fotografem os componentes, não acionem controles desconhecidos."]],
		5:[["SORIN","O ninho se estende por vários compartimentos e dutos."],["BREK","Vamos eliminar as ameaças sem destruir evidências."]],
		8:[["GALEN","Chegamos ao compartimento isolado. A evidência precisa permanecer intacta."],["DARIAN","Limparemos a área antes de qualquer inspeção."]]
	}
]
const AFTER = [
	{
		3:[["BREK","Três setores seguros. A escolta continua."],["DARIAN","Neris, confirme que os cientistas ainda estão conosco."]],
		6:[["NERIS","Equipamentos essenciais preservados. A tempestade ainda está se aproximando."],["BREK","Vamos manter o ritmo até a instalação."]],
		9:[["BASE KARETH","Localização recebida. Continuem pelo corredor indicado."],["DARIAN","A equipe está em deslocamento."]],
		12:[["BREK","Último foco de criaturas eliminado."],["DARIAN","Cientistas em frente. Fecharemos a escolta no acesso da base."]]
	},
	{
		3:[["SORIN","A distribuição de carapaças confirma atividade em mais de uma galeria."],["GALEN","Prossigam. A missão só termina quando isolarmos a origem."]],
		6:[["NERIS","Rotas de retorno registradas. As ferramentas continuam operacionais."],["BREK","Vamos precisar delas mais fundo."]],
		9:[["GALEN","Os sinais convergem para as cavidades profundas."],["DARIAN","Preparem-se para o encontro mais difícil."]],
		12:[["BREK","A rainha caiu. Precisamos retirar Neris imediatamente."],["GALEN","A missão não vale perder um integrante. Levem-na de volta a Arken."]]
	},
	{
		3:[["TOREN · RÁDIO","Recebi as coordenadas dos primeiros compartimentos. A interferência persiste."],["GALEN","Continuem o registro sem extrapolar."]],
		6:[["SORIN","Temos sinais de um ninho desenvolvido. Nada identifica os habitantes anteriores."],["DARIAN","Sigam com a inspeção."]],
		9:[["NERIS","Não conseguimos estabelecer correspondência com sistemas conhecidos."],["GALEN","Não arrisquem ligar nada. Vamos preservar as evidências."]],
		12:[["GALEN","Setor final seguro. Documentem a unidade sem tentar ativá-la."],["DARIAN","A origem continua desconhecida. Registraremos tudo para a próxima análise."]]
	}
]
# [stable key, room, action type, short title, evidence, conversation]
# Interactions are optional and never change the chapter's plot or objectives.
const OBJECTS = [
	[
		["weather_sensor",0,"relay","Sinalizador meteorológico","O equipamento eryndoriano registra a posição do grupo e ajuda a cartografar as passagens ligadas ao acampamento.",[["NERIS","Consegui recuperar as posições dos sinalizadores vizinhos."],["DARIAN","Atualize o mapa. Vamos partir."]]],
		["collector",2,"inspect","Coletor de fauna","A amostragem interrompida mostra uma concentração de parasitas em deslocamento antes da chuva temporal.",[["SORIN","O coletor registrou um deslocamento coletivo."],["BREK","Então o alerta não foi um falso positivo."]]],
		["broken_recorder",5,"inspect","Gravador de campo","O gravador sofreu danos. O trecho recuperável confirma que a equipe de pesquisa iniciou a retirada após o alerta.",[["NERIS","O registro termina no momento em que o comunicado chegou."],["DARIAN","Guarde a cópia. Precisamos seguir."]]],
		["repair_cache",9,"repair","Estojo de manutenção","Ferramentas de campo da instalação permitem reparar parte da blindagem danificada sem interromper a missão.",[["NERIS","Reforcei as placas comprometidas. Não é um reparo completo."],["DARIAN","Ótimo. Reagrupar."]]],
		["rain_sample",13,"sample","Amostra de chuva","Material coletado sob a chuva de deterioração foi isolado para análise posterior. Não se conclui sua composição a partir da amostra.",[["SORIN","Amostra isolada. Só faremos a análise na base."],["BREK","Não deixem ninguém tocar no recipiente."]]],
		["antenna",16,"relay","Antena de posição","A antena permite recuperar a posição aproximada de setores próximos sem confirmar que foram visitados.",[["NERIS","Recuperei coordenadas locais, mas não confirmei a segurança dos setores."],["DARIAN","Marque como cartografados."]]],
		["medkit",20,"medical","Estojo de emergência","Um conjunto de primeiros socorros do levantamento permite Sorin tratar ferimentos superficiais.",[["SORIN","Tratamento de campo concluído. Ainda precisamos chegar à base."],["DARIAN","Entendido."]]],
		["storm_marks",7,"inspect","Registro da vegetação","Ramos e superfícies registram os efeitos da chuva. As marcas ajudam a reconstruir a rota de fuga dos parasitas.",[["SORIN","A direção das marcas coincide com o deslocamento registrado."],["BREK","A passagem deve nos levar à instalação."]]]
	],
	[
		["arken_survey",0,"relay","Sonda de Arken","Leituras de prospecção identificam passagens adjacentes, sem revelar a profundidade completa do ninho.",[["NERIS","A sonda ainda guarda dados do entorno."],["GALEN","Acrescente ao mapa."]]],
		["crystal_sample",3,"sample","Fragmento mineral","Uma amostra de cristal próximo a resíduos orgânicos será analisada por Sorin depois da missão.",[["SORIN","O material mineral não explica a infestação por si só."],["DARIAN","Registre sem quebrar o restante."]]],
		["egg_shell",4,"sample","Casca de eclosão","Uma casca vazia preserva a forma de uma fase juvenil dos Skarvs. A espécie cresce em etapas distintas.",[["SORIN","Isto já eclodiu. Há variação entre os tamanhos das cascas."],["GALEN","Recolha apenas um fragmento."]]],
		["lost_probe",5,"inspect","Sonda danificada","A sonda perdeu contato com Arken após entrar na região de eclosão. A gravação não alcançou a origem da colônia.",[["NERIS","Última transmissão recuperada. Nenhuma leitura da câmara profunda."],["BREK","Vamos ter de verificar pessoalmente."]]],
		["carapace",12,"sample","Carapaça antiga","Uma carapaça descartada demonstra atividade recorrente e tamanhos diferentes, sem determinar o número total de criaturas.",[["SORIN","Mais uma etapa de desenvolvimento documentada."],["GALEN","Prossiga, mas mantenha o grupo à vista."]]],
		["depth_beacon",16,"relay","Marcador de profundidade","As leituras da equipe ajudam a cartografar galerias conectadas à posição atual.",[["NERIS","Tenho as coordenadas da junção."],["DARIAN","Atualize a rota de retorno."]]],
		["tool_case",9,"repair","Kit de contenção","Neris usa ferramentas da expedição para restaurar parte da blindagem de Darian.",[["NERIS","Placas fixadas. Preserve a distância das criaturas maiores."],["BREK","Continuaremos em formação."]]],
		["surface_kit",23,"medical","Ponto de triagem","Sorin utiliza material médico da expedição para estabilizar ferimentos antes da descida.",[["SORIN","Primeiros socorros concluídos."],["GALEN","Guardem o restante para a retirada."]]]
	],
	[
		["entry_survey",0,"relay","Sinalizador da equipe","O transmissor portátil da expedição registra as primeiras ligações entre os compartimentos.",[["TOREN · RÁDIO","Coordenadas recebidas pelo canal local."],["GALEN","Preservem o trajeto de volta."]]],
		["dead_panel",3,"inspect","Painel inerte","O painel não apresenta símbolos legíveis nem reação aos testes passivos. Sua origem e função são desconhecidas.",[["NERIS","Não consigo reconhecer os controles."],["DARIAN","Não tente ativá-los."]]],
		["triage",4,"medical","Posto de primeiros socorros","Sorin improvisa um posto de tratamento usando exclusivamente o material da própria equipe. Os recipientes da nave ficam intocados.",[["SORIN","Usei nosso equipamento. Não sabemos o que há nos recipientes locais."],["GALEN","Correto. Continuem a inspeção."]]],
		["circuit",6,"inspect","Conexão desconhecida","O arranjo dos componentes não corresponde à engenharia eryndoriana. As leituras não são suficientes para interpretar o sistema.",[["NERIS","As conexões não seguem os padrões que conheço."],["GALEN","Apenas documente."]]],
		["residue",20,"sample","Resíduo orgânico","Material desprendido do ninho é separado para observação. Nenhuma conclusão identifica a origem da espécie ou da embarcação.",[["SORIN","A amostra ajuda a estudar o ninho, não seus antigos ocupantes."],["DARIAN","Guarde-a em recipiente isolado."]]],
		["walkway",17,"relay","Leitura de passarela","O mapeamento da equipe registra setores ligados à passarela e possíveis acessos de retorno.",[["NERIS","Consegui cartografar as ligações próximas."],["BREK","Uma rota alternativa pode ser útil."]]],
		["repair_station",14,"repair","Reparo de campo","Neris aplica o kit de manutenção da expedição em uma área de trabalho protegida, sem utilizar sistemas da nave.",[["NERIS","Reparei o que era possível com nossas ferramentas."],["DARIAN","Reúna o equipamento."]]],
		["empty_space",15,"inspect","Vestígio de ocupação","O compartimento conserva marcas de uso e materiais deteriorados. Não há evidência suficiente para determinar seus ocupantes.",[["GALEN","Nada aqui identifica quem utilizou este lugar."],["SORIN","Vou registrar apenas as evidências observáveis."]]]
	]
]
# Optional one-on-one conversations with the current expedition members.
const CREW_TALK = [
	{
		1:[["DARIAN","Brek, você acha que a chuva vai alcançar a instalação?"],["BREK","Não temos margem para descobrir. Vamos concluir a escolta."]],
		3:[["DARIAN","Neris, algum equipamento crítico foi perdido?"],["NERIS","O que importa está conosco. Posso substituir os componentes danificados depois."]],
		4:[["DARIAN","O que você observou nos parasitas?"],["SORIN","Eles parecem reagir ao ambiente, não à presença da equipe. Precisamos estudar as amostras."]]
	},
	{
		1:[["DARIAN","Brek, depois de Kareth você queria uma missão maior."],["BREK","Quero que nosso trabalho seja reconhecido. Mas primeiro saímos daqui inteiros."]],
		2:[["DARIAN","Galen, qual é nossa prioridade se a rota mudar?"],["GALEN","Conservar a equipe. O contrato depende de cumprirmos a missão, não de imprudência."]],
		3:[["DARIAN","Como estão as ferramentas de contenção?"],["NERIS","Operacionais. Cuide para que eu consiga chegar perto quando forem necessárias."]],
		4:[["DARIAN","Consegue determinar a idade da colônia?"],["SORIN","Ainda não. Há várias gerações de cascas, mas precisamos analisar as amostras em Arken."]]
	},
	{
		1:[["DARIAN","Brek, essa missão não era para abordar uma embarcação."],["BREK","O desvio mudou tudo. Vamos descobrir o que podemos sem nos separar."]],
		2:[["DARIAN","Galen, como vamos relatar o que encontramos?"],["GALEN","Fatos, localização e registros. Nenhuma hipótese sem evidência."]],
		3:[["DARIAN","Alguma ideia de como estes sistemas funcionavam?"],["NERIS","Ainda não. A tecnologia não corresponde ao que estudamos em Saeryn."]],
		4:[["DARIAN","Esses organismos nasceram aqui?"],["SORIN","Só sabemos que usam a embarcação como ninho. Não podemos concluir sua origem."]]
	}
]

static func transcript(lines: Array) -> String:
	var parts=PackedStringArray()
	for line in lines:parts.append(str(line[0])+" · "+str(line[1]))
	return "\n".join(parts)
