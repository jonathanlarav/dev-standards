# dev-standards

Personal development standards as Claude Code global skills — design system, code architecture, and AI-friendly development principles.

## What's inside

| Skill | Invoke with | What it covers |
|-------|-------------|----------------|
| `design-system` | `/design-system` | Linear/Vercel-style UI: 4px grid, typography, color system, component patterns, CSS variables |
| `architecture` | `/architecture` | Monorepo structure, file naming, service patterns, API design, testing stack |
| `dev-principles` | `/dev-principles` | 10 principles for AI-agent-friendly, human-readable code |

Skills load **on demand** — their descriptions are always visible to Claude, but the full content only loads when you invoke them. No context window bloat.

## Setup on a new machine

```bash
git clone https://github.com/jonathanlarav/dev-standards.git ~/dev-standards
cd ~/dev-standards && chmod +x install.sh && ./install.sh
```

That's it. Skills are symlinked into `~/.claude/skills/` and immediately available in any Claude Code session.

## Staying up to date

```bash
cd ~/dev-standards && git pull
```

Symlinks point to the repo, so skills update automatically — no re-running the install script needed.

## Using skills in a project

Add a note to any project's `CLAUDE.md` so Claude knows to use them:

```markdown
## Available Standards
Invoke these when needed:
- `/design-system` — UI/visual rules and component patterns
- `/architecture` — Code structure, file naming, API design
- `/dev-principles` — AI-friendly development principles
```

## Adding a new skill

```bash
mkdir -p ~/dev-standards/skills/my-skill
# create ~/dev-standards/skills/my-skill/SKILL.md with frontmatter + content
git add . && git commit -m "feat: add my-skill"
git push
```

The symlink picks it up immediately — no re-running install needed.

## Skill file format

```markdown
---
description: One-line description Claude uses to decide when to load this skill.
---

# Skill Title

Full content here — only loaded when the skill is invoked.
```
