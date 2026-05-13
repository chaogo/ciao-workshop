# Workshop Skill — Design Plan

Companion to the "Mainframe Development with VS Code & AI: 10 Practical Use Cases" workshop. Gamified self-paced challenge runner. ~25 attendees, 3 hours.

---

## Strategic position

Different event from the post-M2 COBOL Map demo. Audience is mainframe developers; goal is getting them onto VS Code + Copilot. Not a tool pitch. The 10 use cases are the curriculum; the skill is the runner.

---

## Format

**Menu not checklist.** Complete any 5 of 10 to unlock the reward GIF. Partial credit branch (1–4 completed) gets a smaller recognition. Avoids punishing the half of the room that won't finish all 10 in three hours.

**Order for early dopamine.**
- Early / visceral: #3 visualize calling flow, #7 doc generation, #5 GnuCOBOL run
- Middle: #2 ISPW, #6 OPCD, #9 review, #10 learn
- Late / external dependencies: #1 Db2 NL, #4 test drivers, #8 Confluence

**Dry run** with 1–2 colleagues on a fresh laptop a week before. Setup friction kills workshops more than content does.

---

## Architecture

GitHub Copilot Agent Skill — a folder of instructions, scripts, and resources Copilot loads when relevant. No VS Code extension, no `.vsix`, no TypeScript build. Stable in VS Code as of early January 2026.

One skill named `workshop`. `SKILL.md` is the orchestrator. State lives in a JSON file in the workspace. Verification done by small scripts the skill references. Invoked explicitly via `/workshop` so it doesn't interfere with normal Copilot use.

Distribution: per-repo via `.github/skills/workshop/` (attendees clone a workshop repo), or personal via `~/.copilot/skills/workshop/` (copied to home dir at workshop start). Repo distribution is simpler for a single event.

---

## Lazy loading

Critical: do NOT dump all 10 challenges into context every turn.

- `SKILL.md` — orchestrator + manifest of 10 challenges as `{id, title, one-line, status}`. Loaded when skill activates (~500 tokens).
- `challenges/N.md` — full content (intro, instructions, hints, rubric). Read by the agent only when that challenge is active.
- `state.json` in workspace — `{active_id, completed_ids, hints_used}`. Read/written via scripts the skill references.

Each turn: SKILL.md + active challenge detail. ~1–2k tokens of static content vs ~15k if all challenges loaded eagerly. Same pattern as Anthropic's skill system — and not a coincidence: GitHub Copilot Agent Skills explicitly support `.claude/skills/` directories alongside `.github/skills/`, the file formats are deliberately aligned.

---

## Verification

Two paths, mixed per challenge:

- **Deterministic** — small scripts the skill invokes (file created? extension installed? command output matches?). Cheap, exact.
- **LLM rubric** — skill instructs Copilot to grade the artifact against a fixed rubric. No separate `vscode.lm` call needed; Copilot is already the agent reading the skill.

Never trust pure self-report. People will speedrun for the GIF.

---

## Reward

- Completed 5+: fetch and display the giphy GIF.
- Completed 1–4: smaller recognition, no GIF (or a different smaller GIF).
- Completed 0: gentle "want to keep going?" prompt.

GIF URL: `https://media0.giphy.com/media/v1.Y2lkPTc5MGI3NjExdnAzOW1jZGI4a3c4ZTlvbnJhcTFrMmdlZ2k4b25sdWsya3cxN2sxMSZlcD12MV9pbnRlcm5hbF9naWZfYnlfaWQmY3Q9Zw/d3FctNAj2OidRYuleq/giphy.gif`

---

## File layout (proposed)

```
.github/skills/workshop/          # or ~/.copilot/skills/workshop/
  SKILL.md                        # orchestrator + manifest, with YAML frontmatter
  challenges/
    01-db2-nl.md
    02-ispw.md
    ...
    10-learn.md
  scripts/
    state.sh                      # read/write state.json
    verifiers/
      verify_01.sh
      verify_03.sh
      ...
  rewards/
    full.md                       # 5+ completed: link to GIF
    partial.md                    # 1–4 completed: smaller recognition
```

State file written to workspace root: `.workshop-state.json` (gitignored).