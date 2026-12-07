# ERYNDOR — Primeiro Contato
**Versão 1.3.1 | Protótipo 3D jogável | Godot 4.7.2 | Android (ARM64) e Windows**

Adaptação original do universo criado por Wesley. Campanha narrativa linear com mapas interligados e exploráveis, câmera ortográfica elevada, tela vertical e combate tático com mira independente nos dois analógicos do celular e no mouse do PC. Sem mapas aleatórios; cada capítulo contém salas, corredores alternativos e áreas opcionais. Conteúdo e artes originais, baseados no planejamento narrativo de Eryndor; o título do livro permanece provisório. Esta é uma primeira versão técnica, com modelos 3D procedurais (sem arte final ou vozes; animações procedurais articuladas).

## Como jogar
- **Android:** toque/arraste à esquerda para movimentar. Pressione em qualquer região livre à direita para disparar continuamente, arrastando o mesmo dedo para girar a mira sem soltar. Os dois analógicos são independentes: ande para um lado enquanto atira para outro. Ao soltar o toque direito, os tiros param. Cinco botões compactos no rodapé: recarga, lâmina, granada, campo e impulso. Munição no topo, apenas como indicador.
- **Windows:** WASD/setas, mouse para mirar, clique esquerdo para disparar, R para recarregar, Espaço ou mouse direito para lâmina, Q para alternar ordens da equipe, E para interagir/conversar/socorrer, G para granada, C para campo cinético, Shift para impulso, Esc para pausar.
- Siga o marcador turquesa, explore rotas alternativas e elimine as ameaças dos setores. O botão MAPA (M no Windows) mostra o mapa tático e a rota recomendada. Salas opcionais guardam suprimentos, inimigos e registros de exploração. Caixas recuperam munição, integridade e armadura.
- Combate: a mira mostra a trajetória desobstruída; marcadores confirmam acertos. No celular, o analógico direito determina a mira sem assistência automática; o esquerdo só movimenta durante o disparo. Ordens de equipe: FORMAR, DEFENDER (segurar posição), FOCAR (concentrar fogo). Aproxime-se de aliado caído e toque SOCORRER. Em segurança, o mesmo botão conversa com aliados próximos; perto de um achado, exibe MAPEAR, EXAMINAR, COLETAR, REPARAR ou TRATAR. MAPA → DIÁRIO reúne os registros do capítulo.
- Arsenal: escolha o membro, arraste o modelo para girar 360°, aproxime/afaste com +/− e use os botões frente/costas. Personalize corpo, pele, cabelo, capacete, uniforme, cores, ombros, mochila e acessórios de arma (Darian, Brek e Galen). O uniforme de Darian altera velocidade e armadura; armas alteram dano, alcance, cadência, capacidade e recarga. O equipamento é salvo.
- Campanha: Kareth → Veldran → nave abandonada. Prólogo e interlúdios com as artes originais do Livro I; glossário aberto por progresso. Veldran exige derrotar a rainha e colocar duas cargas. A identidade do androide permanece um mistério.
- Nova campanha no menu principal: confirme o reinício e mantenha as personalizações. Uma campanha anterior fica disponível para restaurar. Checkpoints gravados localmente. Jogável sem conexão, sem login online obrigatório.

## Execução pelo código
1. Instale a mesma versão do Godot indicada acima.
2. Abra project.godot e pressione F6 na cena bootstrap ou F5 no projeto.
3. Teste automático: `godot --headless --editor --import --quit` e `godot --headless -- --smoke`. Use diretório de perfil temporário para testes.

## Builds e atualização
Cada push na branch main testa o jogo, gera APK e Windows, exporta o conteúdo PCK e publica uma release pública. O manifesto estável é [eryndor-update.json](https://github.com/wesleyrpntrabalho-hub/Eryndor/releases/latest/download/eryndor-update.json). O corpo da release continua um manifesto JSON compatível com os launchers 0.1/0.2.

**Atualização automática, como Brumavale:** instale o APK inicial uma vez. Sempre que abrir o jogo conectado, o launcher consulta o manifesto público direto, sem conta, token ou limite da API do GitHub. Se houver conteúdo mais novo, baixa somente `eryndor-patch.pck`, mostra o progresso, verifica o tamanho, ABI e SHA-256, guarda o pack e carrega antes de abrir a campanha. Se a internet falhar ou o download for danificado, a versão anterior verificada e o jogo integrado continuam disponíveis. O perfil `user://profile.json` não é sobrescrito. A opção **Jogar offline** cancela a consulta; **Verificar novidades agora** nas configurações prepara a atualização para a próxima abertura.

O APK 0.2.0, que já consultava as releases públicas via API, recebe 0.3.0 pelo mecanismo anterior. O conteúdo 0.3.0 também verifica o novo manifesto em segundo plano quando executado por um launcher anterior; a atualização é aplicada na próxima abertura do app. O APK 0.1.0 anterior à publicação do repositório ainda exige seu token de leitura opcional para obter o primeiro patch; o bootstrap original não pode ser modificado sem instalar outro APK. Nunca compartilhe token no chat nem o inclua no código.

O launcher integrado permanece estável; atualizações de motor ou ABI exigem um instalador novo. Os testes automatizados verificam o cache legado, recusa de hash/tamanho/ABI incorretos, recuperação de pack corrompido, instalação real de um PCK e preservação do perfil. Depois de publicar, o CI consulta o manifesto e baixa o pack público sem credenciais.

### 1.3.1 / 1.3.0 · Irmandade de campo
- Painel EQUIPE (Tab no PC) pausa a operação, exibe condição e especialidade de cada integrante, permite solicitar habilidades e mudar ordens individuais. O comando rápido FORMAR/DEFENDER/FOCAR permanece no HUD; os dois analógicos e a barra inferior não mudam.
- Brek: fogo de supressão de 5 s; Galen: cobertura tática de 6 s a até 5 m com redução de 20% de dano. Neris: reparo de campo ou munição em emergência; Sorin: estabilização, tratamento ou resgate de aliado abatido. Alcance, obstáculos, recarga e ferimentos definem disponibilidade. O ferimento narrativo de Neris não pode ser revertido.
- Seguimento, defesa individual, foco no alvo, escolta dos especialistas e apoio próximo. Aliados procuram caminhos seguros fora de ácido e zonas de ataque da rainha, sem atravessar obstáculos ou se teletransportar. Mensagens reativas de risco, resgate, socorro e ordens.
- 1.3.1: rótulos de comando sem quebra vertical e fundo escurecido para leitura e isolamento dos toques.
- Preferências de ordem e recargas conservadas nos checkpoints compatíveis com versões anteriores; efeitos ativos e pedidos pendentes não são duplicados ao restaurar. Elenco original e todas as ondas preservados.

### 1.2.0 · Comportamento hostil
- Flanqueadores cercam e procuram os especialistas da equipe; guardiões Skarv têm blindagem frontal e pontos vulneráveis nas costas; organismos da nave atacam à distância e mantêm espaço. Variantes marcadas por detalhes anatômicos e rótulos táticos. Ataques em turnos limitam a pressão simultânea sem remover ondas ou inimigos.
- Rainha alterna investida, varredura frontal e impacto circular. Telégrafos fixos e avisos no rádio permitem desviar; cobertura bloqueia dano. O painel mostra carapaça, cargas, detonação e vulnerabilidade, preservando o ferimento de Neris e a sequência narrativa.
- Organismos corrosivos deixam poças temporárias de ácido; colisão contínua dos projéteis, dano periódico limitado e limpeza na troca de mapas. Máximo de oito poças. Sem mudança de controle, saves, cronologia ou contagem de inimigos.
- Testes de integração para funções, blindagem, ataques coordenados, fases da rainha, projéteis e perigos ambientais.

### 1.1.1 / 1.1.0 · Interface de comando
- Menu cinematográfico com artes originais de Saeryn, logotipo vetorial exclusivo, estado da campanha, indicador de progresso e atalhos organizados para arsenal, capítulos, arquivo e ajustes. Capítulos em cartões ilustrados com bloqueio por progresso.
- Interface tática renovada: vida e blindagem com valores e barras segmentadas, munição em destaque com aviso de carregador baixo, ícones de ação com recargas e habilidades ativas, comunicador mais discreto, mapa cartográfico e vinheta de dano. Analógicos redesenhados sem alterar o tamanho da zona de toque ou o funcionamento.
- Painéis de diário, arquivos, personalização 360°, interlúdios, configurações e pausa com mesma linguagem visual. Ajustes em uma área rolável para telas menores. Preserva todas as rotas de navegação, controles, campanha, dificuldade, equipamento, gráficos 3D, efeitos de sangue e áudio.
- Interface adaptada a quatro formatos de tela em testes automatizados. 1.1.1 corrige quebra de texto do cartão de campanha e rótulos duplicados nas habilidades após revisão das prévias renderizadas. Vetores originais gerados e armazenados em cache; sem fontes de sistema, bibliotecas ou dependências externas.

### 1.0.0 · Combate visceral e atmosfera
- Respingos direcionais de sangue e fluidos orgânicos conforme impacto, tipo de criatura, intensidade e morte. Ferimentos em Darian e na equipe, efeitos metálicos na blindagem e paredes, fluido de organismos da nave com outra coloração. Manchas irregulares no piso, mesmo após o corpo ser retirado. Opção de desligar sangue nas Configurações.
- Corpos permanecem no cenário depois da animação de queda, sem colisão ou influência nas ondas; geometria estática agrupada por material e descarte dos mais antigos. Limites de 10 corpos, 240 marcas de piso, 160 partículas e 24 nuvens de fumaça, com malhas instanciadas reutilizadas.
- Disparos com clarão orientado pela arma, ejeção de estojos, fumaça, impactos distintos, explosões com detritos e marcas de queimadura. Neblina localizada, poeira e vapores com alterações suaves de luminosidade, sem mudar câmera ou escurecer os mapas.
- Sons originais sintetizados em camadas: quatro armas diferenciadas, recarga, lâmina, blindagem, impactos orgânicos, rugidos, ácido, passos e explosões. Até 14 vozes simultâneas, atenuação com distância/obstrução, três ambientes contínuos (chuva, caverna e motores). Sem dependência de bibliotecas ou arquivos de áudio externos.
- Sem alterações nas estatísticas, lógica de combate, jogabilidade, progressão, controles ou formato de salvamento. Os efeitos são temporários por sessão e não aumentam checkpoints. Testes específicos verificam orçamento dos efeitos, cores, trajetórias, corpos, preferência de sangue e áudio.

### 0.9.0 · Diálogos e investigação de campo
- 39 conversas de chegada, 12 debriefings de objetivos, 11 conversas opcionais individuais e 24 descobertas ambientais nas três fases. Mais de 170 falas originais (texto no comunicador, sem dublagem); alertas e combate têm prioridade, conversas retomam durante deslocamento ou intervalos seguros.
- O mesmo botão contextual de socorro também permite conversar, examinar equipamentos, coletar amostras, cartografar setores adjacentes e utilizar uma estação de reparo/primeiros socorros por capítulo. Encontrar um objeto não o consome automaticamente; reparos e medicina não são desperdiçados se já estiverem completos.
- O mapa distingue áreas visitadas de áreas cartografadas e sinaliza achados conhecidos. Diário em MAPA → DIÁRIO, com registros, evidências e diálogos organizados em ordem de descoberta; o Arquivo do Universo preserva o conteúdo depois da missão.
- Descobertas, cartografia, conversas desbloqueadas e checkpoints persistem. Campanha, chefes, eventos do Livro I, controles, câmera, equipamento, ondas e gráficos intactos. Os novos achados não são obrigatórios para completar capítulos.

### 0.8.1 · Analógicos independentes e HUD compacto
- O toque direito ancora um analógico flutuante, disparando continuamente enquanto pressionado. Arraste para qualquer direção sem soltar; a posição absoluta do toque não aponta a arma. O esquerdo move independentemente. Ao soltar o direito, os tiros cessam.
- Os cinco comandos táticos e de arma ficam em uma única barra no rodapé; munição é um contador no topo. Rádio e indicadores não capturam os dedos. Toques de ambos os analógicos mantêm sua propriedade mesmo sobre botões; um toque separado pode acionar habilidade.
- Testes de gestos reais via viewport, movimento e tiro em sentidos diferentes, terceira interação, cancelamento, HUD em três proporções de tela e preservação das habilidades.

### 0.8.0 · Combate direcional e táticas
- O direcional esquerdo controla simultaneamente movimento e orientação; o toque direito dispara imediatamente e continua enquanto pressionado. Sem mira automática nem giro pelo toque direito; a última direção é mantida ao parar. PC mantém a mira pelo mouse.
- Coberturas físicas em setores dos três ambientes (rocha e módulos de carga): bloqueiam movimento, disparos, projéteis e ataques através do abrigo. A navegação contorna obstáculos. Mapa tático indica coberturas e Darian se agacha atrás delas quando imóvel e sem atirar.
- Granadas: três iniciais, máximo de quatro, uma recuperada por caixa de suprimentos. Trajetória orientada pelo personagem, indicador da área, explosão com dano decrescente e bloqueada por paredes/cobertura; sem dano à equipe. O evento narrativo da rainha permanece obrigatório.
- Campo cinético: 40% de redução de dano por 5 s, 32 s de intervalo entre usos. Impulso biomecânico: +32% de velocidade por 4 s, intervalo de 24 s. Ícones e contadores visíveis no HUD.
- Saves compatíveis com as versões anteriores, estoque de granadas e recargas das habilidades salvos no checkpoint. Sem redução de qualidade gráfica ou de ondas/inimigos.

### 0.7.0 · Animações de combate
- Articulações de quadris, joelhos, tornozelos, ombros, cotovelos, mãos e pescoço. Corrida frontal, lateral e de costas, respiração e poses de mira a duas mãos.
- Recuo visual, carregadores extraídos e recolocados, recarga específica da escopeta, golpe de lâmina térmica e reação a impactos.
- Aliados animam a movimentação, disparo, socorro, ordens, queda e recuperação. Criaturas movem patas, asas e mandíbulas de acordo com perseguição, ataque e morte.
- Animações no arsenal e testes das quatro armas, cinco criaturas e tempos de combate. Gráficos, regras, dificuldade, mapas, campanha e saves preservados.

### 0.6.0 · Combate e inteligência tática
- Projeção de mira pela câmera, dois toques independentes com captura de soltura, carabina/fuzil/SMG mais precisos, escopeta com dispersão em leque, recuo controlado e origem real do disparo na boca da arma.
- Raios XZ com volumes elípticos orientados, detecção do primeiro contato e paredes por travessia exata de células. Mira dinâmica, marcadores de impacto, sons diferenciados e acertos críticos na cabeça.
- Assistência de mira leve e opcional somente no toque (cone de 8°, sem disparo autônomo ou mira através de paredes).
- Criaturas perseguem, sinalizam ataques com indicadores, investem, recuperam-se e reagem aos acertos. Parasitas flanqueiam; organismos de elite da nave disparam projéteis esquiváveis. Rainha e cargas da história preservadas.
- Integridade individual, recarga e cobertura dos companheiros, ordens táticas, socorro de aliados derrubados, auxílio médico de Sorin e engenharia de Neris. Neris ferida pela rainha continua obedecendo ao evento da história.
- Testes específicos de mira, paredes, quatro armas, gestos, esquiva, projéteis, socorro, ordens e suporte, além dos testes de campanha e atualização.

### 0.5.0 · Arsenal e campanha estendida
- Geometria chanfrada original para placas, capacete, botas e armas; rostos com olhos, sobrancelhas, nariz, mandíbula e cabelo, mais opções de biotipo, pele, proteção, cor de luz, mochila e acessórios cosméticos.
- Arsenal com três abas, visualização 360° por arraste, zoom, rotação automática opcional e vistas de frente/costas. As mudanças são persistidas e aplicadas aos modelos jogáveis.
- Nova campanha com confirmação, preservação de equipamento e configurações e troca entre o progresso atual e o backup anterior.
- 24 setores, 36 ligações, 12 objetivos principais e 11 áreas opcionais por capítulo. 46 ondas principais por capítulo, mais ameaças secundárias, elites, reforços e reposição de suprimentos entre ondas. Objetivo de ritmo: aproximadamente 30 minutos por capítulo, variando com a habilidade e exploração.
- Migração dos saves anteriores por objetivos já concluídos e identificadores de setores; caches de suprimentos redesenhados reaparecem no mapa migrado. Cronômetro e total de ameaças no HUD.
- Sem dependência de extensões externas. Os modelos ainda são procedurais e estilizados (não são personagens com rig anatômico e animação esquelética). Blender e glTF podem ser usados numa revisão futura.

### 0.4.0 · Exploração e Livro I
- Câmera ortográfica elevada a aproximadamente 67°, distância vertical 31 m, campo de visão de 32,5 m (40 m na rainha).
- Três mapas autorais, cada um com 10 setores conectados, 13 ligações e atalhos em circuitos. Quatro objetivos principais preservam a sequência; cinco setores opcionais por fase oferecem registros, suprimentos e combates de exploração.
- Paredes e limites naturais com colisão, bloqueio de disparos, caminhos calculados para o grupo e inimigos, mapa tático e marcador de rota.
- 25 páginas de narrativa (prólogo e interlúdios) ilustradas com 20 artes conceituais já produzidas para o Livro I do universo Eryndor. Compressão para dispositivos móveis. As passagens planetárias continuam narrativas, não fases jogáveis.
- Checkpoints antigos migrados por progresso narrativo; coordenadas XY, setores visitados, suprimentos coletados, registros, encontros opcionais e página de história persistem.
- Teste automatizado de conectividade, movimentação, bloqueio de paredes, exploração opcional, imagens e migração.

### 0.2.0 · Revisão de arte
- Solo procedural com trilhas de terra, musgo, umidade, pedra e placas industriais.
- Floresta com árvores de copas irregulares, raízes, folhagens e samambaias; caverna com cristais e ninho; nave com painéis, tubulações, faixas de segurança e consoles.
- Armaduras táticas e armamentos com peças adicionais; carapaças e mandíbulas alienígenas mais detalhadas.
- Novas sombras de contato, iluminação, contraste, indicador do jogador e efeitos de disparo.
- Cache de malhas e lotes MultiMesh por setor para reduzir o trabalho de renderização de cenários.
- Campanha, armas, habilidades e perfil existentes preservados.

**Assinatura:** sem os secrets ERYNDOR_KEYSTORE_BASE64, ERYNDOR_KEY_ALIAS e ERYNDOR_KEY_PASSWORD, o CI gera APK debug com chave temporária. Atualizações de conteúdo continuam funcionando. Para substituição de APK sem desinstalar, configure uma chave estável antes de distribuir a versão definitiva. Nunca versione a chave privada.

## Próximas revisões
Polimento de áudio, direção de arte, narrativa cinematográfica, acessibilidade e testes finais da 1.0.
