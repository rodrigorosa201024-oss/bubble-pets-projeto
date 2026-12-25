# Bubble Pets — Análise e Plano do Novo Mapa
### Frutiger Aero verde • Lobby das Bolhas • Vila das Casas • Roubo de Pets • Varinhas • Melhorias • Proteções • Assistente de IA

> Documento de trabalho (24/12/2026). Baseado nos scripts e no estado atual do teu Studio (`Bubble Pets.rbxl`), incluindo o que já lá está por gravar: loja (`ShopConfig`/`ShopServer`/`ShopController`), `GenerateLobby` e inventário com "Sell All". Nada foi gravado no teu `.rbxl` por mim.

---

## 0. Decisões principais (resumo)

1. **Soprar bolhas só no Lobby principal.** O servidor recusa `BubblePrepare` fora da zona do Lobby. Na Vila a ferramenta de sopro é desligada.
2. **A Vila é outro sítio, longe do Lobby** (mesma place, coordenadas à parte, por ex. `z = 6000`), acedida por **portal/estação de teleporte** no Lobby e por um **Quadro de Casas** (lista de jogadores no servidor).
3. **Cada jogador tem um lote/casa na Vila.** Pode montar/expandir/ decorar a casa, escolher que pets ficam expostos em bolhas (vitrine) e comprar proteções.
4. **Roubo de pets:** só se roubam pets **expostos** na casa (nunca o inventário). Roubo é demorado (canal de 3–5 s), tem cooldown e é validado 100% no servidor. O dono pode comprar **proteções** (escudo, alarme, fechadura, guarda, seguro).
5. **Varinhas:** a palhinha inicial passa a ser a **Varinha de Bolhas** base. As melhorias compram-se com moedas na Loja de Varinhas (fluxo, precisão, sorte, moedas, paciência). **Cada pet desbloqueia a sua varinha temática** (16 pets = 16 varinhas), com visual e bónus passivo próprio.
6. **Mapa:** gerado por **Luau procedural** (peças + Terrain) — rápido, fácil de ajustar e barato. **Blender 5.3** (já instalado) só para **props herói** (árvores-bolha, quiosques curvos, varinhas, telhados) exportados em FBX para o Studio. Modelos dos pets e rascunhos podem usar o `generate_mesh`/`generate_procedural_model` do MCP do Studio e ser refinados no Blender.
7. **Assistente de IA:** usar o **servidor MCP oficial do Roblox Studio** (já integrado no Studio, atualizado em Dez/2026) ligado a um cliente (Claude Code, Codex, OpenCode…), com **permissões restritas** e confirmação manual para guardar/publicar. Nada de IA a mexer em DataStores de produção.

---

## 1. Análise do jogo atual (o que já existe)

### 1.1 Loop principal de sopro
- Ferramenta `palhinha inicial` (StarterPack): segurar → a bolha cresce até 1 e depois encolhe até 0, em ciclo (curva triangular `BlowConfig.fillProgress`, 1,2 s por fase na base). **A bolha nunca rebenta sozinha**; o jogador larga onde quiser.
- Ao largar: `BubbleRelease` no servidor classifica:
  - `cancel` se segurou menos de `MIN_HOLD` (0,08 s) → não dá nem tira nada;
  - `perfect` no centro da zona (35% da largura) → streak sobe e moedas ×2;
  - `good` dentro da zona → streak sobe;
  - `miss` fora da zona → **sem prémio** e streak reinicia.
- `BlowConfig`: `GROW_TIME=1.2`, `BASE_ZONE_HALF=0.11`, `MIN_ZONE_HALF=0.045`, `ZONE_SHRINK_PER_5=0.011`, `PERFECT_RATIO=0.35`, `BASE_SPEED=1/1.2`, `SPEED_STEP_5=0.09`, `SPEED_STEP_10=0.13`, `MAX_SPEED=1.55`, zona em posição aleatória 0,18–0,82, `SESSION_TIMEOUT=8`, `IDLE_TIMEOUT=10`.
- Streak: a cada 5 acertos a zona encolhe e o enchimento acelera; a cada 10 há bónus extra. `MAX_TIER=5`.
- Pet: sorteado no servidor **ao premir** (`BubblePrepare`), chance base 20% (`PET_CHANCE=0.20`), garantia (`PET_PITY=8`, primeiro pet garantido até ao 3.º sopro para contas novas). Se a aba da raridade estiver cheia (5, ou 8 com More Space), o pet fica **pendente** (`PendingPet`) durante 300 s: trocar por um antigo ou vender o novo.
- Moedas: base 2 por bolha, perfect ×2, `CoinBoost` +10%/nível, bolhas de moedas (pool de 12 s), bónus de raridade por streak.

### 1.2 Pets e raridades
- `PetConfig` tem 16 pets: Bubble Cat, Duck, Bunny, Fox, Owl, Panda, Bear, Wolf, Tiger, Griffin, Dragon, Phoenix, Unicorn, Cosmic Dragon, Golden Dragon, Hydra.
- Raridades (chance / venda):

| Raridade | Chance | Venda |
|---|---|---|
| Common | 75% | 10 |
| Uncommon | 10% | 25 |
| Rare | 6% | 75 |
| Epic | 5% | 250 |
| Legendary | 3% | 1000 |
| Mythic | 1% | 5000 |

- Inventário (`InventoryController`): abas por raridade, max 5 por aba (8 com `MoreSpace`), bolhas flutuantes, viewport 3D, Equipar/Desequipar/Vender, troca quando cheio e botão **Sell All** (já existe no código atual).
- ⚠️ **Gap importante:** no `ReplicatedStorage.PetModels` ao vivo só existe o modelo **Bubble Dragon** (MeshPart + SurfaceAppearance + bolha + highlights). O `PlayerData.addPet` recusa qualquer pet sem modelo em `PetModels`. Ou seja, hoje só o Bubble Dragon pode ser guardado. **Falta criar os modelos dos outros 15 pets.** O plano inclui isso (Blender/MCP).

### 1.3 Loja atual (já no teu Studio, por gravar)
- `ShopConfig.Upgrades`: Luck (+0,1% pet/nível, 100/300/1000), PerfectZone (+0,008 zona/nível, 100/300/1000/2500/5000), CoinBoost (+10%/nível, idem), StreakPatience (+2 s/nível, idem).
- Robux (IDs ainda 0 = "Unavailable"): Small Pack 2500 moedas, Medium 7000, Large 18000; Gamepass VIP (recuperar 1 pet roubado uma vez, anel dourado, +1 expositor em casa) e MoreSpace (8 pets por aba).
- A loja é **só UI** (`ShopController`). Não há lojas físicas no mapa — o plano cria 5 quiosques no Lobby que abrem os painéis.

### 1.4 Lobby atual
- `Workspace.Lobby_Plaza`: 236 peças — tábua de spawn (`Spawn_Deck_Wood` 24×24), 7 anéis de pavimento (R24 a R84, 24 segmentos cada), borda creme, postes/lâmpadas, píer de 62 de comprimento e 10 postes submersos, disco de areia de 200. Extensão: x ±99, z −99..168, y até 2,5.
- `ServerScriptService.Script` = `GenerateLobby`: gera `Workspace.GeneratedLobby` com cúpula de vidro, piscina central, 8 pilares, caminho principal e 40 bolhas ambiente (não está corrido; o lobby ao vivo é a `Lobby_Plaza`).
- `Lighting`: `BubbleSoftAtmosphere/Bloom/ColorCorrection/SunRays/Sky` — já em mood Aero suave.
- Estética e UI (`UIStyle`: FredokaOne, gradientes Aqua/Blue/Ocean/Pink/Violet/Sun/Mint/Coral, painéis de vidro arredondados) já encaixam no Frutiger Aero.

---

## 2. Novo mapa — Frutiger Aero verde

### 2.1 Princípios visuais
- Verde-folha, menta, turquesa, azul-céu, branco creme, vidro azulado e toques de neon suave.
- Água limpa e brilhante, cúpulas de vidro, superfícies polidas, curvas grandes, folhagem limpa, bolhas por todo o lado (ambiente + UI).
- Luz: `ClockTime 13–14`, `Ambient 180,220,230`, `OutdoorAmbient 190,225,235`, `Brightness 2.5–3`, Atmosfera suave (densidade 0.25, haze 1.2, glare 0.4), Bloom 0.8, ColorCorrection saturação +0.25, SunRays suave, neblina azul-clara ao longe.
- Paleta sugerida (RGB):

| Nome | Cor | Uso |
|---|---|---|
| Leaf | 96, 214, 150 | relva, folhas, telhados |
| Mint | 170, 240, 200 | detalhes, caminhos secundários |
| Teal | 70, 200, 200 | água, neon, anéis |
| Sky | 130, 210, 255 | vidro, água, céu |
| Aqua | 180, 235, 245 | painéis de vidro |
| White | 255, 255, 252 | estruturas, pilares |
| Cream | 247, 236, 208 | areia, madeira clara |
| Sun | 255, 232, 150 | luzes quentes, moedas |
| Coral | 255, 150, 130 | telhados/avisos (uso raro) |

Materiais: `SmoothPlastic` (base limpa), `Glass` (transparência 0,4–0,7 para cúpulas/bolhas), `Neon` (anéis e sinais, transparência 0,1–0,3), `Grass`/`LeafyGrass` só no terreno, `Wood`/`Planks` em decks e píer. Evitar `Concrete`/`Slate` no Frutiger Aero.

### 2.2 Lobby — "Praça das Bolhas" (centro 0,0,0; raio ~120)
- **Chão:** disco de relva r=120; praça central em anéis (creme/teal) r=56; passeio em anel r=56–72; caminhos radiais para lojas, portal e píer.
- **Centro:** fonte/cúpula de vidro (bolha gigante translúcida r≈13 sobre piscina r≈15), anel neon teal, partículas de bolhas a subir. É o ponto de encontro.
- **Spawn:** deck de madeira a sul (0, 0, +42), `SpawnLocation` virado para norte (já existe um `SpawnLocation_NorthFacing`).
- **5 quiosques-lojas** em arco a norte, raio 44, ângulos 210°/240°/270°/300°/330°:
  1. **Varinhas & Melhorias** — upgrades da varinha (moedas).
  2. **Varinhas dos Pets** — coleção/equipar as 16 varinhas temáticas.
  3. **Proteções da Casa** — escudo, alarme, fechadura, guarda, seguro.
  4. **Loja da Casa** — expansões de casa, expositor extra, decoração.
  5. **Mercado de Bolhas** — vender pets, Sell All, histórico de roubos.
  Cada quiosque: base cilíndrica branca, 4 postes, cúpula de vidro, balcão, telhado/avental colorido por loja, placa com o nome (SurfaceGui) e PointLight suave.
- **Jardim de Bolhas:** árvores-bolha (tronco branco + copa de 3–5 esferas glass/neon em tons de verde/menta/azul), bancos curvos, lâmpadas poste, sebes baixas, flores simples (esferas pequenas).
- **Píer + lago** (a sul/sudeste, reaproveitar o píer existente) e zona de descanso.
- **Estação da Vila** (a norte, z≈−92): arco de vidro com dois postes e anel neon + tapete de teleporte. Placa "Vila das Bolhas →". Um **Quadro de Casas** ao lado (SurfaceGui/UI ao aproximar) lista casas de jogadores no servidor.
- **Regra de sopro:** todo o Lobby é zona válida (`BlowZone`), menos dentro das lojas? Simples: círculo r=100 em torno de (0,0,0). Fora disso, `BubblePrepare` devolve `nil` e a UI de precisão esconde.

### 2.3 Vila das Bolhas — bairro residencial (longe; por ex. centro 0, 0, 6000)
- **Acesso só por teleporte:** portal do Lobby → chega ao teu lote; "Voltar ao Lobby" num tapete/UI; Quadro de Casas → teleporta para a casa de outro jogador.
- **Sem sopro:** a ferramenta é desselecionada ao entrar na Vila e `BubblePrepare` recusa. Aqui só se: monta/decora a casa, gere os pets expostos, visita casas e rouba.
- **Layout:** praça central pequena com fonte e bolhas, 24–40 lotes circulares (raio 40–60 cada, 40×40 studs) em volta de um rio/canal ou caminhos de pedra clara; cada lote com:
  - placa com nome do dono e nível da casa;
  - tapete de teleporte (chegada);
  - plataforma da casa (o jogador constrói por cima);
  - 3–8 **pedestais de exposição** (bolhas de vidro grandes com o pet dentro, nome e raridade por cima).
- **Casas por nível** (compráveis com moedas na Loja da Casa):
  1. **Cápsula Bolha** (grátis) — base circular, 1 divisão, 3 pedestais.
  2. **Casa Menta** (2 500) — telhado curvo verde, 2 divisões, 5 pedestais.
  3. **Villa Aero** (10 000) — 2 pisos, cúpula de vidro, jardim, 8 pedestais (+1 com VIP).
- **StreamingEnabled = true** e separação por pastas (`Workspace.Lobby`, `Workspace.Vila`) para a Vila só carregar quando lá se está.

### 2.4 Tabela de zonas

| Ação | Lobby | Vila (própria casa) | Vila (casa de outro) |
|---|---|---|---|
| Soprar bolhas / ganhar moedas | ✅ | ❌ | ❌ |
| Comprar melhorias/varinhas/proteções | ✅ (lojas) | ❌ | ❌ |
| Montar/editar casa | ❌ | ✅ | ❌ |
| Expor/retirar pets | ❌ | ✅ | ❌ |
| Roubar pet exposto | ❌ | ❌ | ✅ |

---

## 3. Casas, exposição de pets e roubo

### 3.1 Casa e exposição
- Cada jogador no servidor recebe um lote livre (atribuído no `PlayerAdded`; libertado no `PlayerRemoving`). A casa é construída a partir de um template (`ServerStorage.HouseTemplates.Capsula/Menta/Villa`) e o layout de decoração vem do DataStore.
- **Modo Construção:** botão "Minha Casa" → catálogo de peças (paredes, telhados, janelas, móveis, plantas, tapetes, luzes), encaixe em grelha (grid 2 studs), rodar 90°, vender peça (devolve 50%). Limite de peças por nível (ex. 60/120/200). Guardar layout como lista `{ id, tipo, x, y, z, rot }` (não guardar Instances no DataStore).
- **Exposição (vitrine):** escolher até N pets do inventário para mostrar nos pedestais. Pets expostos:
  - rendem **moedas passivas** enquanto o dono está online: `1 moeda/min × multiplicador da raridade (1/2/4/8/16/40)`, máximo acumulado 8 h;
  - **são os únicos que podem ser roubados** — o resto do inventário está seguro.
- Casa gravada em `PlayerData_v3` (secção 6.1). Quando o dono sai, a casa fica "adormecida" (não aparece na Vila) — v1 não tem roubo offline, para ser justo.

### 3.2 Fluxo de roubo (servidor autoritativo)
1. Ladrão vai ao **Quadro de Casas** → escolhe uma casa de jogador no servidor → teleporta-se para o tapete de chegada.
2. Aproxima-se de um pedestal com pet exposto → botão "Roubar" (E/ProximityPrompt).
3. Servidor valida: distância, casa certa, pet exposto, proteções, cooldowns, limite de roubos, ladrão não é o dono, dono não está com "bolha de spawn/novato".
4. **Canal de roubo** de 3 s (5 s se a casa tiver Fechadura): barra de progresso para o ladrão e para o dono se estiver por perto; se o ladrão se mexer/apanhar dano/sair, cancela.
5. Sucesso: o pet passa do perfil do dono para o inventário do ladrão (se estiver cheio, vai para "Pets Roubados" com overflow), o pedestal esvazia, rebenta uma bolha (BubbleFX), o alarme toca se existir, o dono recebe notificação, e ambos os perfis são gravados.
6. **Limites:** 1 roubo por casa a cada 10 min; máximo 3 roubos por hora por jogador; não se rouba o mesmo dono duas vezes em 1 h; **proteção de novato**: casas de contas com menos de 24 h de jogo (ou primeira casa) ficam com escudo grátis 48 h.
7. **Registo:** `audit` simples (quem roubou quem, quando, pet) para o dono ver no Mercado e para moderação.

### 3.3 Proteções da casa (Loja de Proteções, moedas; alguns pacotes Robux)
| Item | Efeito | Níveis / preço sugerido |
|---|---|---|
| **Bolha-Escudo** | Bloqueia roubos durante X tempo ou até N tentativas; rebenta com efeito visível | 1h/250, 4h/700, 1 dia/1500 (comprável de novo) |
| **Fechadura de Bolha** | Canal de roubo +2 s por nível e -15% chance de sucesso por nível | 3 níveis: 600 / 1500 / 3500 |
| **Alarme de Bolhas** | Quando roubam, o dono é avisado, o ladrão fica marcado 30 s (ícone/rasto) e não pode roubar outra casa durante 2 min | 800 |
| **Guarda-Bolha** | Chance de bloquear o roubo (25%/40%/60%) e "rebentar" o ladrão de volta ao tapete | 1200 / 2800 / 6000 |
| **Seguro de Pet** | Recupera 1 pet roubado (por compra; VIP mantém o "1x para sempre") | 1200 ou 49 R$ |
| **Pedestal Extra / Expansão** | +2 pedestais ou upgrade de casa | Loja da Casa |

> Importante: as proteções são compradas com **moedas** (loop saudável) e algumas com Robux; nunca são pay-to-win total — o escudo tem duração e o roubo continua possível com esforço.

---

## 4. Varinhas e melhorias

### 4.1 Varinha de Bolhas (base)
Substitui a `palhinha inicial` por uma ferramenta criada pelo servidor conforme a varinha equipada (`WandConfig`). A varinha tem:
- **Nível/aparência:** Palhinha → Varinha de Vidro → Varinha Aero → Varinha de Cristal → Varinha Arco-Íris (muda com o total de melhorias ou compra na loja).
- **Estatísticas de sopro** (tabela `WandConfig`):

| Melhoria | Efeito por nível | Níveis | Custos (moedas) |
|---|---|---|---|
| Fluxo (FillSpeed) | +8% velocidade de enchimento | 5 | 100 / 300 / 1000 / 2500 / 5000 |
| Precisão (Zone) | +0,008 de meia-zona (como o PerfectZone atual) | 5 | 100 / 300 / 1000 / 2500 / 5000 |
| Sorte (Luck) | +0,1% chance de pet | 3 | 100 / 300 / 1000 |
| Moedas (CoinBoost) | +10% moedas | 5 | 100 / 300 / 1000 / 2500 / 5000 |
| Paciência (Streak) | +2 s antes do streak reiniciar | 5 | 100 / 300 / 1000 / 2500 / 5000 |

- As compras continuam validadas no servidor (`ShopServer`/`PlayerData.purchaseUpgrade`) — só muda o nome/UI para "Melhorias da Varinha" e aplica-se no cálculo do `BlowConfig`/`PetServer`.
- **Migração:** `Upgrades` antigos do perfil passam a ser os níveis da varinha; nada se perde.

### 4.2 Varinhas específicas dos pets (16)
- Ao **obter um pet pela primeira vez**, recebe a varinha desse pet (desbloqueio permanente, mesmo que venda o pet depois). Popup "✨ Nova Varinha: Varinha do Bubble Cat!" com animação de bolha.
- Cada varinha: cor/gradiente próprio (segue a cor da raridade + tema do pet), estilo de bolha (`BubbleFX`), som de sopro próprio e **bónus passivo pequeno** (não substitui as melhorias; soma-se):

| Pet | Raridade | Varinha | Bónus passivo (exemplo) |
|---|---|---|---|
| Bubble Cat | Common | Varinha Bigodes | +0,5 s de paciência de streak |
| Duck | Common | Varinha Pato | +2% moedas |
| Bunny | Common | Varinha Orelhas | +0,002 de zona |
| Fox | Uncommon | Varinha Rabo | +5% moedas em perfect |
| Owl | Uncommon | Varinha Coruja | +0,2% chance de pet |
| Panda | Uncommon | Varinha Bambu | +1 s paciência |
| Bear | Rare | Varinha Mel | +4% moedas |
| Wolf | Rare | Varinha Uivo | +0,004 de zona |
| Tiger | Rare | Varinha Listras | +0,3% chance de pet |
| Griffin | Epic | Varinha Asa | +6% moedas |
| Dragon | Legendary | Varinha Dragão | +0,5% chance de pet |
| Phoenix | Legendary | Varinha Fénix | moedas de bolha +15% |
| Unicorn | Legendary | Varinha Arco-Íris | +0,006 de zona |
| Cosmic Dragon | Mythic | Varinha Cósmica | +1% chance de pet + anel de bolhas |
| Golden Dragon | Mythic | Varinha Dourada | +20% moedas |
| Hydra | Mythic | Varinha Hidra | 10% de chance de bolha dupla (2 prémios) |

- UI: menu "Varinhas" (no inventário e na Loja de Varinhas dos Pets) com grelha, pré-visualização 3D, equipar, e candado "Obtém o pet X para desbloquear".
- As melhorias compradas (4.1) aplicam-se à varinha equipada; as passivas do pet são independentes.

---

## 5. Lojas e UI no Lobby
- 5 quiosques físicos com `ProximityPrompt` → abrem o painel correspondente (reaproveitar `ShopController`, criar `WandController`, `ProtectionController`, `HouseController`, `MarketController`).
- Melhorias visuais: painéis de vidro arredondados (já existem no `UIStyle`), ícones de bolha, sons suaves.
- HUD: moedas, streak, botão Lojas, botão Minha Casa/Vila, botão Inventário (já existe), indicador de proteção ativa.
- `ShopConfig` passa a ter `Upgrades`, `Wands`, `Protections`, `House`, `Robux` (já tem `Products`/`Gamepasses`; manter IDs 0 até criares os produtos).

---

## 6. Arquitetura técnica

### 6.1 Datastore (`PlayerData_v3`, migração de `PlayerData_v2`)
```lua
profile = {
  nextId = 1,
  coins = 0,
  pets = { { id = "p1", name = "Bubble Dragon" } },
  wands = {
    unlocked = { ["Palhinha"] = true, ["Wand_BubbleDragon"] = true },
    equipped = "Wand_BubbleDragon",
    upgrades = { Flow = 1, Zone = 0, Luck = 0, Coins = 2, Patience = 1 }, -- nomes novos; migrar Luck/PerfectZone/CoinBoost/StreakPatience
  },
  house = {
    tier = 1, plotStyle = 1,
    layout = { { id = "wall_1", x = 0, y = 0, z = 0, rot = 0 }, ... }, -- max 200 peças
    display = { "p1", "p5" },        -- ids de pets expostos (máx 3/5/8/9 com VIP)
    protections = { shieldUntil = 0, shieldCharges = 0, lock = 0, alarm = false, guard = 0, insurance = 0 },
    lastPassiveClaim = 0,
  },
  processedReceipts = {},
  audit = { ... }, -- últimos 20 eventos de roubo
  canSave = true,
}
```
- `PlayerData` publica Attributes: `OwnedPets`, `Coins`, `Upgrades` (JSON), `WandsUnlocked`, `EquippedWand`, `HouseInfo`, `ProtectionInfo`. Cliente só lê.
- Gravação atómica: todas as alterações de roubo/troca fazem `publish` + save (com `pcall`); nunca confiar no cliente.
- Autosave 60 s já existe; manter. Handler para `PlayerRemoving`/`BindToClose` já existe.

### 6.2 RemoteEvents/RemoteFunctions (ReplicatedStorage)
- Já existem: `BubblePrepare`, `BubbleRelease`, `BubbleShow`, `PetReward`, `SellPet`, `SellAllPets`, `CoinReward`, `CoinBubbles`, `CollectCoinBubble`, `ResolveSwap`, `EquipPet`, `UnequipPet`, `BuyUpgrade`, `UpgradePurchaseResult`.
- Novos: `BuyProtection`, `BuyHouseItem`, `HouseSaveLayout`, `HouseSetDisplay`, `VisitHouse` (teleport), `StartSteal`, `CancelSteal`, `StealResult`, `WandEquip`, `WandEquipResult`, `OpenHouseMenu`, `HouseListUpdate`.

### 6.3 Regra "só soprar no Lobby"
- `PetServer.BubblePrepare`: antes de tudo, verifica se o caractere está dentro de `Workspace.Lobby` (distância ao centro < 100 e y dentro de um intervalo) e se o jogador não está na Vila. Se não, `return nil`.
- `MapConfig`/`ZoneConfig` com `LOBBY_CENTER`, `LOBBY_RADIUS = 100`, `VILA_CENTER = Vector3.new(0, 0, 6000)`.
- Cliente: ao entrar na Vila, `PrecisionUI.hide()`, desequipa a varinha e mostra UI da Vila.
- Teleporte: server-side `character:PivotTo(...)` com `task.wait(0.2)` e `StreamingEnabled` já ativo; opcionalmente fade de ecrã no cliente.

### 6.4 Estrutura de Workspace
```
Workspace/
  Lobby/            (gerado por MapGenerator; inclui Spawn, 5 lojas, jardim, portal, Quadro de Casas)
  Vila/             (gerado por VilaGenerator: praça + 24-40 lotes vazios com placas e tapetes)
  Terrain           (ilha do Lobby; ilha da Vila longe)
  AmbientBubbles/   (bolhas decorativas animadas)
```
- `ServerStorage/MapTemplates/{HouseCapsula, HouseMenta, HouseVilla, Pedestal, Kiosk}`: templates clonados pelo servidor.
- `ReplicatedStorage/Configs/`: `WandConfig`, `HouseConfig`, `ProtectionConfig`, `StealConfig`, `MapConfig`.
- `ServerScriptService/Services/`: `HouseService`, `StealService`, `WandService`, `ProtectionService`, `MapBuilder`, `TeleportService`.

### 6.5 Alterações concretas nos scripts atuais
| Script | Alteração |
|---|---|
| `BlowConfig` | Adicionar `WandConfig` stats (speed/zone multipliers lidos do jogador), zona do Lobby. |
| `PetServer` | Checar zona do Lobby; aplicar upgrades da varinha; ao ganhar pet, desbloquear varinha do pet (`PlayerData.unlockWand`); remover pets só até 5/8. |
| `PlayerData` | Novo schema v3 com migração v2→v3 (upgrades antigos → `wands.upgrades`); API de casa/varinha/proteção; publicação de attributes. |
| `ShopConfig` / `ShopServer` / `ShopController` | Renomear secção para "Melhorias da Varinha"; juntar catálogo de varinhas/proteções/casa; manter validação. |
| `PrecisionUI` / `LocalScript` da ferramenta | Varinha equipada define visual/som; bloquear UI na Vila; remover palhinha fixa do StarterPack (criar Tool via servidor). |
| `InventoryController` | Botão "Varinhas", "Expor na casa", "Sell All" já existe. |
| `PetClient` | Suportar pets expostos na casa (mesma lógica de aura, mas presos ao pedestal). |
| `GenerateLobby` (Script) | Substituir por `MapBuilder`/`MapGenerator` modular que gera Lobby e Vila (não correr dois geradores ao mesmo tempo). |

---

## 7. Pipeline de assets e terreno — decisão

### 7.1 Decisão: **procedural em Luau para o mapa + Blender para props herói + MCP para rascunhos**
| Camada | Ferramenta | Porquê |
|---|---|---|
| Layout do Lobby, Vila, lojas, casas, anéis, caminhos, água | **Luau procedural** (Part/Terrain API, script na Command Bar ou `MapBuilder`) | Rápido, determinístico, fácil de mudar tamanhos/cores, zero imports, ocupa pouco, funciona com StreamingEnabled. |
| Terreno (ilhas, colinas, praia, lago) | **Roblox Terrain** (`Terrain:Fill...` ou `Terrain:ReadVoxels` / escultura simples) | Voxel nativo, colisão e água incluídas, não pesa como meshes. |
| Props herói (árvores-bolha, quiosques curvos, fonte, varinhas, telhados, estátuas, decoração) | **Blender 5.3 via Python** → FBX | Formas orgânicas/curvas bonitas que peças básicas não fazem; reutilizáveis. |
| Rascunhos rápidos, pets em falta, materiais | **Roblox MCP**: `generate_procedural_model`, `generate_mesh`, `generate_material` | Zero fricção para bloquear o jogo já; refinar os que ficarem no Blender. |

### 7.2 Regras do Blender → Roblox (para não dar asneira)
- Exportar **FBX** (recomendado pela Roblox; glTF/OBJ também importam). No export: Path Mode **Copy** + **Embed Textures**; Forward **Z Forward**; Up **Y Up**; Apply Scalings **FBX Unit Scale** (ou Unit System None no Blender = 1 unidade = 1 stud).
- Limites: **≤ 20 000 triângulos por mesh**; uma material por mesh; UV map única; aplicar rotação/escala; normais para fora; geometria fechada (sem faces de espessura zero).
- Pivô: centro da base (chão) para props; punho para varinhas. Escala em studs (ex.: árvore 12–18 studs, quiosque 14×14, varinha 3–4 studs).
- Texturas: 256–512 px para props de 5–10 studs, 1024 para 20 studs; `SurfaceAppearance` (albedo/normal OpenGL/roughness/metalness/emissive) só quando vale a pena; para estilo Aero, muitas vezes basta `Color` + `Material` + `Neon`/`Glass` no Studio.
- Importar pelo **3D Importer** do Studio → guardar em `ReplicatedStorage/Assets/Props` como Model com MeshParts e reutilizar no gerador (não espalhar cópias únicas pelo Workspace).
- Nomes: `Prop_BubbleTree_A`, `Prop_Kiosk_Shell`, `Wand_Dragon`, `House_Roof_Menta`.

### 7.3 Blender já instalado
- **Blender 5.3** instalado via winget (`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`). Dá para gerar props por script Python (`blender --background --python script.py`) e exportar FBX automaticamente.

### 7.4 Terreno
- Lobby: ilha circular r≈140 com praia creme, colinas suaves verdes atrás (norte), lagoa a sul ligada ao píer.
- Vila: ilha/arquipélago próprio a `z≈6000` (ex. 260×260) com colinas baixas, rio/canal central, árvores-bolha decorativas.
- `Workspace.Terrain.WaterColor` teal claro, `WaterTransparency 0.15`, `WaterReflectance 0.6`, ondas suaves.
- Regeneração: um `MapBuilder` apaga e recria `Workspace.Lobby`/`Workspace.Vila` (com confirmação) — nunca tocar em `Terrain` sem guardar backup.

---

## 8. Assistente de IA no Roblox Studio (MCP)

### 8.1 O que existe hoje (Dez/2026)
- O Studio tem um **servidor MCP integrado**: Assistant → `…` → **Manage MCP Servers** → **Enable Studio as MCP server**. Liga-se por "Quick connect" (Claude Code, Codex CLI, Claude Desktop, Cursor, Gemini CLI, VS Code…) ou por config JSON. O plugin oficial `Roblox/roblox-studio-agent-plugin` liga Claude/ChatGPT/Codex ao MCP do Studio.
- Ferramentas úteis: `execute_luau` (Edit/Client/Server), `multi_edit`/`script_read`/`script_search`/`script_grep`, `search_game_tree`, `inspect_instance`, `generate_mesh`, `generate_procedural_model`, `generate_material`, `generate_animation`, `start_stop_play`, `open_place`/`save_place` (desde 16/12/2026), subagentes e skills.
- **Permissões** ficam numa aba MCP na Start Page do Studio; o agente pede o que falta e **nada muda até aprovares no Studio**. Guardar/publicar pede confirmação.
- Corre com privilégios de **plugin/Command Bar** (pode mais que um Script normal) — por isso as permissões e o backup são obrigatórios.

### 8.2 Como vamos usar
- **Setup:** atualizar o Studio (o ecrã mostra "Restart to update"), duplicar o `.rbxl` para `Bubble Pets - DEV.rbxl`, abrir a cópia, abrir Assistant → Manage MCP Servers → Enable Studio as MCP server → Quick connect ao cliente escolhido (OpenCode/Claude Code/Codex).
- **Fluxo "Map Builder":** pedir ao assistente para **escrever/editar módulos** (`ServerScriptService/MapBuilder`, `MapGenerator.lua`) e correr o gerador em `Edit` mode; nunca construir 300 peças à mão por conversa.
- **Tarefas boas para a IA:** gerar o Lobby e a Vila a partir de `MapConfig`; criar quiosques e placas; gerar rascunhos de modelos de pets em falta; gerar árvores-bolha com `generate_procedural_model`; corrigir erros de Luau; escrever testes de lógica (`StealService`).
- **Permissões restritas:** dar acesso só a `Workspace/Lobby`, `Workspace/Vila`, `ReplicatedStorage/Configs`, `ServerScriptService/MapBuilder`, `ReplicatedStorage/Assets`; **negar** `DataStoreService`, `MarketplaceService`, `PlayerData` de produção, `ServerStorage` de backups e o `.rbxl` original.
- **Regras de ouro:** nunca `save_place`/publish sem pedir; nunca correr `execute_luau` com `DataStore` de produção; pedir sempre `git`-like diff/backup antes de mudar scripts de economia; testar em playtest (Edit changes ficam após o playtest; mudanças em Server/Client só valem no playtest).
- **Prompt exemplo:** "Lê `WandConfig.lua` e `MapConfig.lua`. Cria `ServerScriptService/MapBuilder` que gera `Workspace.Lobby` com os 5 quiosques nas posições do config, usando os templates em `ServerStorage/MapTemplates`. Não toques em `PlayerData`, `ShopServer` nem `Terrain`. Mostra-me o plano antes de correr."
- **Assistente dentro do jogo (para jogadores)?** Não recomendo para construir o mapa em runtime (risco de segurança/abuso). Se no futuro quiseres um guia para jogadores, faz-se depois com TextChatService + servidor externo, sem permissões de edição.

---

## 9. Roadmap (por fases, com critérios de fim)

**Fase 0 — Preparação (1 dia)**
- Backup: duplicar `Bubble Pets.rbxl` → `Bubble Pets - DEV.rbxl`; atualizar Studio; ativar MCP com permissões restritas.
- Criar `Configs.lua` (`MapConfig`, `WandConfig`, `HouseConfig`, `ProtectionConfig`, `StealConfig`).
- ✅ Critério: configs carregam no Studio sem erro; backup aberto.

**Fase 1 — Lobby Frutiger Aero (2–3 dias)**
- Correr `MapGenerator.lua` (protótipo já incluído em `BubblePets/codigo/MapGenerator.lua`) numa pasta nova `Workspace.Lobby` (substituir a `Lobby_Plaza` só depois de aprovares).
- 5 quiosques + portal + jardim + bolhas ambiente; `SpawnLocation`; `StreamingEnabled`.
- Regra "só soprar no Lobby" no `PetServer` e no cliente.
- ✅ Critério: entrar no jogo, spawn no deck, soprar só no Lobby, UI de precisão aparece/esconde certo.

**Fase 2 — Vila e casas (3–5 dias)**
- `VilaGenerator` (lotes + praça + tapetes + placas); `HouseService` (templates, modo construção, layout no DataStore); `PlayerData_v3` com migração; Quadro de Casas + teleporte.
- ✅ Critério: dois jogadores no mesmo servidor veem as casas um do outro, cada um edita só a sua, layout persiste após rejoin.

**Fase 3 — Exposição de pets e roubo (3–4 dias)**
- Pedestais, escolher pets expostos, rendimento passivo; `StealService` (canal 3 s, cooldowns, limites, auditoria); proteção de novato; UI de notificação.
- ✅ Critério: teste com 2 clientes: A expõe pet, B rouba com canal, A perde o pet e recebe aviso, dados persistem após rejoin; B não consegue roubar inventário nem repetir.

**Fase 4 — Varinhas (2–3 dias)**
- `WandConfig` com 16 varinhas; `PlayerData.unlockWand` ao ganhar pet; `WandService`/Tool dinâmica; UI de varinhas; migração dos upgrades atuais.
- ✅ Critério: ganhar Bubble Dragon desbloqueia a Varinha Dragão; equipar muda visual/som/bónus; comprar melhoria aplica-se no sopro seguinte.

**Fase 5 — Lojas, proteções e economia (2–3 dias)**
- Quiosques funcionais (Prompts), `ShopController` atualizado, `ProtectionService` (escudo/fechadura/alarme/guarda/seguro), Loja da Casa, Mercado; preços e Robux IDs.
- ✅ Critério: comprar/ativar cada proteção; escudo bloqueia roubo e gasta carga; seguro devolve 1 pet; tudo validado no servidor.

**Fase 6 — Conteúdo, polimento e IA (contínuo)**
- Modelos dos 15 pets em falta (+ varinhas) via MCP/Blender; props herói em Blender; animações; sons; playtests; ajustes de balanceamento; doc de operação.
- ✅ Critério: 16 pets e 16 varinhas a funcionar; mapa final sem peças soltas; playtest com 4+ jogadores.

---

## 10. Riscos e cuidados
- **Exploits:** nunca confiar no cliente para roubo, compras, teleporte ou persistência. Validar distância, dono, cooldown, saldo e capacidades no servidor. Rate-limit nos RemoteEvents (já existe padrão `allowRequest`).
- **Perda de dados:** `PlayerData_v3` com `canSave`; migração testada com perfil antigo; backup antes de correr geradores.
- **Performance:** StreamingEnabled; pastas por zona; limites de peças por casa (60/120/200); bolhas ambiente com Heartbeat simples (sem física); modelos de pets leves (<5k tris cada).
- **Economia:** começar com preços sugeridos; ajustar após testes. Não vender proteções só por Robux — moedas também.
- **Justiça no roubo:** escudo de novato, limite de 1 pet por casa/10 min, casa offline não roubável, seguro acessível.
- **Geradores duplicados:** apagar `Lobby_Plaza`/`GeneratedLobby` antigos quando o novo Lobby for aprovado; manter só um `MapBuilder` ativo.

---

## 11. Ficheiros entregues
- `BubblePets/PLANO_BUBBLE_PETS.md` — este plano.
- `BubblePets/codigo/MapGenerator.lua` — protótipo para a Command Bar do Studio que cria `Workspace.AeroLobby_Proto` (praça verde Frutiger Aero, 5 quiosques, jardim de bolhas, portal e bolhas ambiente) **sem apagar nada existente**. Só correr quando quiseres testar (idealmente na cópia DEV).
- Análise técnica de apoio em `.freebuff/studio/` (árvore do jogo, scripts atuais, diffs) e `.freebuff/bubble/` (scripts do ficheiro guardado).

## 12. Próximo passo recomendado
1. Duplicar o `.rbxl` para DEV e atualizar o Studio.
2. Correr `MapGenerator.lua` na cópia DEV e olhar para o Lobby novo.
3. Aprovar o layout (posições dos quiosques, cores) e só depois avançar para a Vila/casas (Fase 2).
