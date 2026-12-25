# Skills instaladas neste PC (25/12/2026)

Lista completa das skills ativas nas pastas usadas pelo Freebuff, Claude, OpenCode (Rune) e Superpowers: **76 skills no total**. As pastas completas ficam neste PC (total ~142 MB, sobretudo `design-taste-frontend` com 112 MB e `last30days` com 19 MB); por isso o backup leva só a lista. Para levares as pastas, copia as que precisares do teu perfil.

## 1. `~/.agents/skills` — 43 skills

agent-reach, approving-passkeys, cavecrew, caveman, caveman-commit, caveman-compress, caveman-discover, caveman-evidence-review, caveman-explore, caveman-help, caveman-learn, caveman-manage, caveman-optimize, caveman-review, caveman-setup, caveman-stats, cold-email, copywriting, customer-research, design-taste-frontend, frontend-design, impeccable, investigate-first, last30days, lean-build, marketing-council, marketing-plan, marketing-psychology, megacave, migration, offers, ponytail, pricing, prospecting, safe-refactor, sales-enablement, seo-audit, shadcn, surgical-patch, ui-ux-pro-max, ultracave, verify-and-stop, web-design-guidelines

## 2. `~/.claude/skills` — 27 entradas (ligações às mesmas skills + 2 próprias)

- Próprias: find-skills, playwright-cli
- Ligações (symlinks): agent-reach, cavecrew, caveman, caveman-commit, caveman-compress, caveman-discover, caveman-evidence-review, caveman-explore, caveman-help, caveman-learn, caveman-manage, caveman-optimize, caveman-review, caveman-setup, caveman-stats, investigate-first, last30days, lean-build, megacave, migration, ponytail, safe-refactor, surgical-patch, ultracave, verify-and-stop

## 3. `~/.config/opencode/skills` — 16 skills

anatomy, blueprint, diagram-animation, explainer-video, isometric-animation, remotion-best-practices, remotion-captions, remotion-create, remotion-docs, remotion-interactivity, remotion-markup, remotion-multimedia, remotion-render, visual-explainer, visual-learning, whiteboard-animation

## 4. Plugin Superpowers — 15 skills

Pasta: `~/.claude/plugins/cache/anthropic-plugin-directory/superpowers/7.1.0-522986dabe61/skills`

brainstorming, diagnosing-superpowers, dispatching-parallel-agents, executing-plans, finishing-a-development-branch, receiving-code-review, requesting-code-review, subagent-driven-development, systematic-debugging, test-driven-development, using-git-worktrees, using-superpowers, verification-before-completion, writing-plans, writing-skills

## 5. Outras ferramentas ligadas às skills

- **OpenCode (Rune) v2.6.6**: CLI em `C:\Users\rodri\AppData\Roaming\rune-opencode.stable\cli\2.6.6-x64-f91d737a6ff1\opencode-cli.exe`; config em `C:\Users\rodri\.config\opencode\opencode.json` (plugin Superpowers; MCPs `context7`, `shadcn`).
- **Agent Reach 1.6.3**: CLI `C:\Users\rodri\.local\bin\agent-reach.exe`; skill em `~/.agents/skills/agent-reach` e `~/.claude/skills/agent-reach`.
- **last30days**: em `~/.agents/skills/last30days`.
- **yt-dlp** (reels Instagram públicos): `%LOCALAPPDATA%\Programs\Python\Python314\Scripts\yt-dlp.exe`.
- **Transcrição de reels**: `ffmpeg` do Agent Reach (`~/.agent-reach/tools/ffmpeg/bin/ffmpeg.exe`) + script `%TEMP%\opencode\transcribe_reel.py` (faster-whisper, modelo `small`).
