# Resumo desta conversa (Freebuff — Bubble Pets)

> 24–25/12/2026. Este resumo substitui o histórico do chat quando continuares noutro computador. O chat completo ficou guardado neste PC (e, se possível, em `CONVERSA_COMPLETA.md`).

---

## 1. O que o utilizador pediu, por ordem

1. Analisar o jogo Roblox **Bubble Pets** (`C:\Users\rodri\Documents\Bubble Pets.rbxl` e o estado aberto no Roblox Studio).
2. Montar um plano concreto para: novo mapa **Frutiger Aero verde** com lojas; bairro distante com casas onde os pets ficam guardados e podem ser roubados (estilo "steal a brainrot" com pets em bolhas); decidir **Blender vs procedural/terreno**; e incorporar um **assistente de IA** no Roblox Studio que edita o jogo e constrói partes simples do mapa.
3. Depois, ajustar o plano: **só se sopra bolhas no Lobby principal** (onde os jogadores se reúnem); na **Vila** só se vai a casa, monta-se a casa e roubam-se pets dos outros; os jogadores compram **melhorias para a varinha** e recebem **varinhas específicas de cada pet**; podem comprar **proteção para a casa**.
4. Pediu uma análise de marketing/mercado: se o plano dá **fama e Robux** ou será "só mais um jogo", usando as skills `last30days`, `agent-reach` e skills de marketing; pesquisar os jogos mais populares do Roblox, o que dizem sobre "AI slop" no Roblox/YouTube etc.
5. Pediu ajuda para **continuar o chat noutro computador** (ficou fora vários dias): opções Remote, Cloud, ou backup + pasta limpa. Escolheu a opção 3 (pasta limpa + backup) e pediu para eu preparar tudo e enviar para Google Drive ou GitHub privado.

---

## 2. O que foi feito

### 2.1 Análise do jogo
- Li o `.rbxl` guardado (formato binário com chunks Zstandard; parsers Python em `referencia/freebuff_scratch/rbxl_*.py`) e extraí os scripts para `.freebuff/bubble/parsed/`.
- Li o estado **ao vivo** do Studio (árvore do DataModel + 37 scripts) via Command Bar → Output → UIA (`pywinauto`), guardado em `.freebuff/studio/` e copiado para `referencia/freebuff_scratch/studio/`.
- Descobertas principais:
  - Loop de sopro: segurar faz a bolha crescer/encolher em ciclo; largar na zona verde dá `good`/`perfect`; fora dá `miss`; curtinho (<0,08 s) cancela sem penalizar; o erro reinicia o streak.
  - 16 pets no `PetConfig`, 6 raridades (chances 75/10/6/5/3/1; venda 10/25/75/250/1000/5000), inventário 5 por raridade (8 com MoreSpace), **Sell All** já existe.
  - Loja já existe no Studio por gravar (`ShopConfig`/`ShopServer`/`ShopController`): melhorias Luck/PerfectZone/CoinBoost/StreakPatience, packs Robux e gamepasses VIP/MoreSpace (IDs ainda 0). VIP já menciona "recuperar 1 pet roubado uma vez", anel dourado e +1 expositor em casa.
  - `ServerScriptService.Script` = `GenerateLobby` (cria um lobby Frutiger Aero; não estava corrido). O lobby ao vivo é `Lobby_Plaza` (236 peças).
  - **Só o Bubble Dragon tem modelo** em `ReplicatedStorage.PetModels`; os outros 15 pets não podem ser guardados até criar modelos.
  - Nada foi gravado no `.rbxl`. Houve uma tentativa de usar `HttpService` (em memória) para uma bridge local; o Studio bloqueou IPs privados e pediu confirmação "Dangerous Command Detected". Tentei repor `HttpEnabled=false` sem confirmação; confirmar nas Game Settings se gravar neste PC.
- Instalei **Blender 5.3** (winget) para os props herói; não foi usado ainda.

### 2.2 Plano do jogo — `BubblePets/PLANO_BUBBLE_PETS.md`
Inclui: análise do jogo atual; novo mapa Frutiger Aero verde (paleta, Lobby com Praça das Bolhas, 5 quiosques, jardim de bolhas, portal; Vila das Bolhas longe em `z≈6000`); regras de zonas; casas (3 níveis, Construção, exposição de pets, rendimento passivo); roubo justo (canal 3–5 s, cooldowns, escudo de novato 48 h, casa offline não roubável, proteções: escudo/fechadura/alarme/guarda/seguro); varinhas (base com 5 melhorias + 16 varinhas de pet com bónus); arquitetura (`PlayerData_v3`, RemoteEvents, `MapConfig`, StreamingEnabled, regra "só soprar no Lobby" no servidor); pipeline de assets; MCP oficial do Studio; roadmap em 7 fases; riscos.

### 2.3 Protótipo — `BubblePets/codigo/MapGenerator.lua`
Script para colar na Command Bar do Studio (modo Edit): cria `Workspace.AeroLobby_Proto` com chão/relva, praça, cúpula de vidro, 5 quiosques com placas, jardim de bolhas, portal e bolhas ambiente animadas. **Não apaguei nada** nem testei no Studio.

### 2.4 Análise de mercado/marketing — `BubblePets/ANALISE_MERCADO_MARKETING.md`
- Método: skill `last30days` (motor correu, mas Reddit/web do motor estavam sem chaves/bloqueados), Agent Reach (pesquisa Reddit/YouTube; leitura de posts bloqueada), pesquisa web direta e dados públicos de Dez/2026.
- Conclusões: "steal/grow" está saturado (Steal An Egg chegou a 14,3M CCU em 19/09/2026; Steal a Brainrot ~80–140k médios em Dez/2026, estimativas de receita ~$1–4M/mês; passes 299/375/7999 R$; Roblox fica 30%, DevEx $0,0038/R$). IA não é penalizada (80% dos top 100 usam; maioria dos jogos criados com IA não é jogada). "AI slop" é criticado por UI/arte inconsistente e pay-to-win. Algoritmo premeia retenção (play-through, bounce, dias/tempo jogados, retenção 28 dias).
- Veredito: o plano pode dar fama/Robux se executar bem (sopro como diferencial, visual Aero, roubo justo) + retenção + marketing; como está (só 1 modelo, sem polimento) seria mais um.
- Inclui: conselho de marketing simulado (Hormozi, Godin, Sharp, Dunford, Sutherland), plano AARRR, estrutura de preços, mensagem para criadores, adaptação de SEO para a página do Roblox, roadmap de 90 dias, metas (D1 ≥25%, D7 ≥8%, likes ≥85%, conversão 2–5%) e fontes.

### 2.5 Continuar noutro PC
- Opções explicadas: **Remote** (comanda o PC de casa, precisa de Desktop aberto/acordado), **Cloud** (cópia na nuvem; funciona com PC desligado; gasta as mesmas horas do plano; chats arquivam após 7 dias por omissão; sem Roblox Studio/Blender), e **backup + pasta limpa** (escolhida).
- Criada esta pasta `BubblePets_Projeto` com o plano, a análise, o protótipo, a referência técnica, `RETOMAR_AQUI.md` e este resumo. A pedido do utilizador, a cópia do `Bubble Pets.rbxl` foi retirada do backup e juntou-se a lista das skills instaladas (`SKILLS_INSTALADAS.md`).

---

## 3. Estado atual / o que falta

- [ ] Testar o `MapGenerator.lua` numa cópia DEV do jogo.
- [ ] Ativar MCP oficial do Studio e implementar a Fase 1 (Lobby, quiosques, portal, regra do Lobby).
- [ ] Criar os 15 modelos de pets em falta + 16 varinhas.
- [ ] Vila, casas, roubo, proteções, lojas, `PlayerData_v3`.
- [ ] Alpha de 5 minutos com 10–20 kids; thumbnails/clipes/updates semanais.
- [ ] Confirmar `HttpService` desligado se gravares neste PC (não foi confirmado; nada foi gravado no `.rbxl`).

## 4. Decisões para não repetir
- Não voltar a correr a bridge HTTP local (Studio bloqueia 127.0.0.1).
- Não construir tudo à mão: usar `MapGenerator`/`MapBuilder` para o layout e Blender/MCP só nos props herói.
- O Cloud do Freebuff não substitui o Roblox Studio; o jogo/testes precisam de um PC com Studio.
- Manter este backup privado (contém dados/caches do jogo; sem o ficheiro `.rbxl`).
