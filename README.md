# ERYNDOR — Primeiro Contato
**Versão 0.4.0 | Protótipo 3D jogável | Godot 4.7.2 | Android (ARM64) e Windows**

Adaptação original do universo criado por Wesley. Campanha narrativa linear com mapas interligados e exploráveis, câmera ortográfica elevada, tela vertical e combate de mira independente. Sem mapas aleatórios; cada capítulo contém salas, corredores alternativos e áreas opcionais. Conteúdo e artes originais, baseados no planejamento narrativo de Eryndor; o título do livro permanece provisório. Esta é uma primeira versão técnica, com modelos 3D procedurais (sem arte final, vozes ou animação esquelética).

## Como jogar
- **Android:** toque/arraste à esquerda para movimentar. Toque à direita para mirar e atirar; arraste com o dedo direito para ajustar a direção enquanto dispara. Solte para parar. Botões inferiores recarregam e usam a lâmina. Movimentação e disparo funcionam simultaneamente.
- **Windows:** WASD/setas, mouse esquerdo para mirar/disparar, R para recarregar, Espaço ou mouse direito para lâmina, Esc para pausar.
- Siga o marcador turquesa, explore rotas alternativas e elimine as ameaças dos setores. O botão MAPA (M no Windows) mostra o mapa tático e a rota recomendada. Salas opcionais guardam suprimentos, inimigos e registros de exploração. Caixas recuperam munição, integridade e armadura.
- Arsenal: selecione membros da equipe, uniforme, cor, capacete e arma (Darian, Brek e Galen). O uniforme de Darian altera velocidade e armadura; armas alteram dano, alcance, cadência, capacidade e recarga. O equipamento é salvo.
- Campanha: Kareth → Veldran → nave abandonada. Prólogo e interlúdios com as artes originais do Livro I; glossário aberto por progresso. Veldran exige derrotar a rainha e colocar duas cargas. A identidade do androide permanece um mistério.
- Checkpoints gravados localmente. Jogável sem conexão, sem login online obrigatório.

## Execução pelo código
1. Instale a mesma versão do Godot indicada acima.
2. Abra project.godot e pressione F6 na cena bootstrap ou F5 no projeto.
3. Teste automático: `godot --headless --editor --import --quit` e `godot --headless -- --smoke`. Use diretório de perfil temporário para testes.

## Builds e atualização
Cada push na branch main testa o jogo, gera APK e Windows, exporta o conteúdo PCK e publica uma release pública. O manifesto estável é [eryndor-update.json](https://github.com/wesleyrpntrabalho-hub/Eryndor/releases/latest/download/eryndor-update.json). O corpo da release continua um manifesto JSON compatível com os launchers 0.1/0.2.

**Atualização automática, como Brumavale:** instale o APK inicial uma vez. Sempre que abrir o jogo conectado, o launcher consulta o manifesto público direto, sem conta, token ou limite da API do GitHub. Se houver conteúdo mais novo, baixa somente `eryndor-patch.pck`, mostra o progresso, verifica o tamanho, ABI e SHA-256, guarda o pack e carrega antes de abrir a campanha. Se a internet falhar ou o download for danificado, a versão anterior verificada e o jogo integrado continuam disponíveis. O perfil `user://profile.json` não é sobrescrito. A opção **Jogar offline** cancela a consulta; **Verificar novidades agora** nas configurações prepara a atualização para a próxima abertura.

O APK 0.2.0, que já consultava as releases públicas via API, recebe 0.3.0 pelo mecanismo anterior. O conteúdo 0.3.0 também verifica o novo manifesto em segundo plano quando executado por um launcher anterior; a atualização é aplicada na próxima abertura do app. O APK 0.1.0 anterior à publicação do repositório ainda exige seu token de leitura opcional para obter o primeiro patch; o bootstrap original não pode ser modificado sem instalar outro APK. Nunca compartilhe token no chat nem o inclua no código.

O launcher integrado permanece estável; atualizações de motor ou ABI exigem um instalador novo. Os testes automatizados verificam o cache legado, recusa de hash/tamanho/ABI incorretos, recuperação de pack corrompido, instalação real de um PCK e preservação do perfil. Depois de publicar, o CI consulta o manifesto e baixa o pack público sem credenciais.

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
Arte final e rigging de personagens, animações, iluminação e performance em Android real, áudio completo, mais zonas nas três fases, direção de arte e narrativa cinematográfica refinadas.
