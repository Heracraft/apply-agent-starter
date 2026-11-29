# Job application agent

**First time here?** When a user points you at this repository, start with `.claude/skills/setup/SKILL.md`:
explain what it does and offer to set everything up for them (asking for secrets with `repose-ask --secret`)
or to let them follow the README themselves.

This repository helps one person apply to jobs. Their facts live in `profile/`; each application
gets a folder in `applications/`.

- No profile yet, or the user wants to add experience: use `.claude/skills/onboarding/SKILL.md`.
- A job link, "apply to ...", "find me roles", or a Job Alerts event: use `.claude/skills/apply/SKILL.md`.
- Never put anything on a resume or form that `profile/` does not support. Ask the user instead.
- Commit after each application so the user can see it.
