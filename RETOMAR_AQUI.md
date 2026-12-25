# RETOMAR AQUI — Bubble Pets

> Guia para continuares o projeto noutro computador (ou depois de uma pausa).
> Criado a 25/12/2026. Lê primeiro este ficheiro e o `CONVERSA_RESUMO.md`.

---

## 1. O que está nesta pasta

```
BubblePets_Projeto/
├── RETOMAR_AQUI.md              ← este guia
├── CONVERSA_RESUMO.md           ← o que foi feito e decidido nesta conversa
├── SKILLS_INSTALADAS.md         ← nomes e pastas das 76 skills instaladas
├── BubblePets/
│   ├── PLANO_BUBBLE_PETS.md     ← plano completo do jogo/mapa/sistemas
│   ├── ANALISE_MERCADO_MARKETING.md ← análise de mercado, AI slop e plano de marketing
│   └── codigo/
│       └── MapGenerator.lua     ← protótipo do Lobby (para a Command Bar do Studio; NÃO testado)
└── referencia/
    └── freebuff_scratch/        ← cópia da pasta `.freebuff` que criei na sessão:
        ├── studio/tree.json     ← árvore do jogo ao vivo (Workspace, scripts, etc.)
        ├── studio/live_src/     ← 37 scripts extraídos do Studio ao vivo
        ├── studio/diff_*.txt    ← diferenças entre o ficheiro guardado e o Studio ao vivo
        ├── bubble/parsed/       ← scripts extraídos do `.rbxl` guardado + names.json
        ├── rbxl_*.py            ← parsers usados para ler o `.rbxl`
        └── studio_*.py/.lua     ← helpers para a Command Bar do Studio (pywinauto)
```

> **Importante:** a pasta `referencia/` é só leitura/consulta. Não a abras no Roblox Studio.

---

## 2. Estado do projeto (o que é verdade hoje)

- **O ficheiro `.rbxl` NÃO foi alterado por mim e não está neste backup** (removido a pedido). O original fica neste PC em `C:\Users\rodri\Documents\Bubble Pets.rbxl`. Tudo o que está na pasta `referencia/` é cópia do que já existia.
- No teu Studio (ao vivo, quando li a 24/12/2026) existiam coisas **por gravar** no `.rbxl`:
  - `ReplicatedStorage.ShopConfig`, `ServerScriptService.ShopServer`, `StarterPlayerScripts.ShopController` (loja de upgrades de moedas + packs Robux + VIP/MoreSpace; IDs de produtos ainda 0).
  - `ServerScriptService.Script` = `GenerateLobby` (gera um lobby Frutiger Aero; não estava corrido).
  - `PlayerData` com upgrades, `purchaseUpgrade`, `grantProductCoins`, `processedReceipts`, limite 8 com MoreSpace, DataStore `PlayerData_v2`.
  - `PetServer` com Sell All, upgrades aplicados, relógio do servidor, cancelar sopro muito curto sem penalizar.
  - `ReplicatedStorage.PetModels` só tem **Bubble Dragon** (1 modelo). Os outros 15 pets do `PetConfig` não têm modelo, e o `PlayerData.addPet` recusa pets sem modelo — logo só o Bubble Dragon pode ser guardado hoje.
- **Blender 5.3** ficou instalado neste PC (via winget), mas não foi usado para gerar assets.
- **Não testei** o `MapGenerator.lua` no Studio, nem corrido o jogo. Não fiz playtests.
- **Aviso:** tentei ler o Studio com `HttpService.HttpEnabled = true` em memória para uma bridge local, mas o Studio bloqueia IPs privados. Tentei repor `false`, sem confirmação. **Nada foi gravado.** Se gravares o jogo neste PC, confirma em Game Settings que "Allow HTTP Requests" está desligado. Neste PC, o original está em `C:\Users\rodri\Documents\Bubble Pets.rbxl`; guarda uma cópia segura.

---

## 3. Decisões já tomadas (resumo)

### Jogo / mapa
1. **Soprar bolhas só no Lobby principal** (Praça das Bolhas). O servidor recusa `BubblePrepare` fora da zona do Lobby.
2. **Vila das Bolhas** é um bairro longe (por ex. `z ≈ 6000`, mesma place), acedido só por portal/teleporte + Quadro de Casas. Lá só se monta a casa, se expõem pets e se roubam pets de outros.
3. **Cada jogador tem lote/casa** (3 níveis: Cápsula Bolha grátis, Casa Menta 2 500, Villa Aero 10 000) e pedestais de exposição (3/5/8, +1 com VIP).
4. **Roubo justo:** só pets expostos; canal de 3 s (5 s com fechadura); 1 roubo/casa/10 min, 3/hora; casa offline não roubável; escudo de novato 48 h; seguro; proteções (escudo, fechadura, alarme, guarda, seguro).
5. **Varinhas:** Varinha de Bolhas base com 5 melhorias (Fluxo, Precisão, Sorte, Moedas, Paciência); **cada pet desbloqueia uma varinha temática** (16 varinhas, tabela de bónus no plano).
6. **Mapa Frutiger Aero verde:** paleta, layout do Lobby (5 quiosques, jardim de bolhas, portal), layout da Vila, iluminação.
7. **Pipeline:** mapa procedural em Luau + Terrain; Blender só para props herói; MCP oficial do Studio para rascunhos/pets em falta. Guia de IA com permissões restritas no plano.
8. **Roadmap em 7 fases** (Fase 0 preparação → Fase 6 conteúdo/polimento) no `PLANO_BUBBLE_PETS.md`.

### Mercado / marketing (ver `ANALISE_MERCADO_MARKETING.md`)
- O plano pode dar dinheiro/fama, mas o conceito sozinho é "mais um jogo" no género saturado de roubar pets.
- Diferenciais: **sopro** (timing/precisão), **visual Frutiger Aero verde**, **roubo justo/cozy steal**.
- IA não é penalizada no Roblox (80% dos top 100 usam); o que afunda é falta de retenção/polimento.
- Prioridades: primeiro minuto perfeito; 16 pets + 16 varinhas + 3 casas antes de lançar; 2–5 thumbnails; 3–5 clipes/semana; update semanal; medir D1/D7/likes.
- Monetização recomendada: 2x Moedas ~299 R$, VIP ~399 R$, packs de moedas repetíveis; **não** vender admin commands/traps por Robux.
- Análise do conselho de marketing, roadmap de 90 dias e mensagem para criadores estão no ficheiro.

---

## 4. Próximos passos recomendados

1. **Duplicar** o `Bubble Pets.rbxl` original (neste PC, em `C:\Users\rodri\Documents`) para `Bubble Pets - DEV.rbxl` e só trabalhar na cópia DEV.
2. Atualizar o Roblox Studio e ativar o **MCP oficial** (Assistant → Manage MCP Servers → Enable Studio as MCP server) com permissões restritas.
3. Correr `BubblePets/codigo/MapGenerator.lua` na Command Bar do Studio (na cópia DEV) para gerar `Workspace.AeroLobby_Proto` e ver o Lobby novo.
4. Implementar a **Fase 1** do plano: Lobby, 5 quiosques, portal e regra "só soprar no Lobby".
5. Criar os modelos dos **15 pets em falta** + as 16 varinhas.
6. Só depois: Vila, casas, roubo, proteções e lojas.
7. Antes de lançar: fechar o primeiro minuto, thumbnails, página do jogo em inglês, alpha com 10–20 kids, 5 clipes, 10–20 criadores.

---

## 5. Como continuar noutro computador

1. Instala o **Freebuff Desktop** (ou usa `https://freebuff.com` no browser) e inicia sessão na **mesma conta**.
2. Abre esta pasta (`BubblePets_Projeto`) como projeto (File → Open Folder) — ou, se estiveres na Cloud, usa um chat Cloud.
3. Cola no primeiro chat uma mensagem do tipo:

   > Lê `RETOMAR_AQUI.md` e `CONVERSA_RESUMO.md` nesta pasta. O projeto é o jogo Roblox Bubble Pets. Depois lê `BubblePets/PLANO_BUBBLE_PETS.md` e `BubblePets/ANALISE_MERCADO_MARKETING.md`. Continua a partir do estado descrito. Não alteres o `.rbxl` sem backup e avisa antes de mexer no Roblox Studio.

4. Para trabalhar no jogo a sério precisas do **Roblox Studio** e (se fores usar) do **Blender** instalados no novo PC. O Freebuff Cloud não tem Studio nem Blender; serve para planear, escrever docs e código.
5. Notas de ambiente deste PC: Python 3.14, `pywinauto`, Blender 5.3, OpenCode (Rune) e Agent Reach. As skills instaladas estão listadas em `SKILLS_INSTALADAS.md` (nomes e pastas em `~/.agents/skills`, `~/.claude/skills`, `~/.config/opencode/skills` e no plugin Superpowers). Se quiseres essas ferramentas no novo PC, copia as pastas ou instala-as à parte.

---

## 6. Privacidade
- Este pacote tem dados do teu jogo e caches de análise; mantém o repositório **privado** e não o partilhes publicamente.
- Não há tokens nem palavras-passe nesta pasta (os helpers do Studio não os guardam).
- O `Bubble Pets.rbxl` não está neste backup; mantém o original guardado em segurança.
