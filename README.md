# ERYNDOR — Primeiro Contato
**Versão 0.2.0 | Protótipo 3D jogável | Godot 4.7.2 | Android (ARM64) e Windows**

Adaptação original do universo criado por Wesley. Campanha linear, câmera ortográfica elevada, tela vertical e combate de mira independente. Sem mapas aleatórios. Conteúdo e artes originais, baseados no planejamento narrativo de Eryndor; o título do livro permanece provisório. Esta é uma primeira versão técnica, com modelos 3D procedurais (sem arte final, vozes ou animação esquelética).

## Como jogar
- **Android:** toque/arraste à esquerda para movimentar. Toque à direita para mirar e atirar; arraste com o dedo direito para ajustar a direção enquanto dispara. Solte para parar. Botões inferiores recarregam e usam a lâmina. Movimentação e disparo funcionam simultaneamente.
- **Windows:** WASD/setas, mouse esquerdo para mirar/disparar, R para recarregar, Espaço ou mouse direito para lâmina, Esc para pausar.
- Siga o marcador turquesa, elimine as ameaças dos setores e mantenha a equipe viva. Caixas de suprimentos recuperam munição, integridade e armadura.
- Arsenal: selecione membros da equipe, uniforme, cor, capacete e arma (Darian, Brek e Galen). O uniforme de Darian altera velocidade e armadura; armas alteram dano, alcance, cadência, capacidade e recarga. O equipamento é salvo.
- Campanha: Kareth → Veldran → nave abandonada. Interlúdios narrados ilustrados com modelos animados; glossário aberto por progresso. Veldran exige derrotar a rainha e colocar duas cargas. A identidade do androide permanece um mistério.
- Checkpoints gravados localmente. Jogável sem conexão, sem login online obrigatório.

## Execução pelo código
1. Instale a mesma versão do Godot indicada acima.
2. Abra project.godot e pressione F6 na cena bootstrap ou F5 no projeto.
3. Teste automático: `godot --headless --editor --import --quit` e `godot --headless -- --smoke`. Use diretório de perfil temporário para testes.

## Builds e atualização
Cada push na branch main dispara o workflow Build Eryndor: testa a campanha, gera APK e build Windows, exporta PCK e publica release pública com manifesto SHA-256. Arquivos: Eryndor.apk, Eryndor-Windows.zip, eryndor-patch.pck e manifest.json.

Para instalar, baixe a versão em **Releases**, sem login. O APK inicial é instalação manual. O PCK não exige reinstalar o APK: o launcher confere builds e ABI do manifesto, baixa e verifica SHA-256, monta o pack em arquivo separado, conserva o perfil e usa o conteúdo local offline quando não há conexão. O launcher é estável; mudanças de motor/launcher/ABI exigem instalador novo.

O repositório é público. O instalador 0.2.0 consulta a release pública automaticamente ao iniciar e verifica o PCK sem credenciais. O launcher embutido no 0.1.0 continua precisando de um token fine-grained opcional de leitura de Contents do repositório para receber o primeiro patch sem reinstalar. Nunca compartilhe um token no chat ou inclua-o em commits. O progresso permanece em user://profile.json; atualizações de conteúdo não alteram esse perfil.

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
