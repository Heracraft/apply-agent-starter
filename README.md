# apply-agent-starter

An AI agent that applies to internships and new-grad jobs for you. It learns your background once,
then writes a one-page resume for each job and fills in the application.

## What you need

- A [repose](https://repose.run) machine with Claude Code logged in
- Optional: a [Job Alerts](https://recruiting.herakraft.co/developers) Realtime plan, to apply to new roles
  automatically

## Start

1. Put this repository on your repose machine and open your agent in it.
2. Tell it: **"Run the onboarding skill."** It interviews you about your jobs, projects and classes and
   saves everything in `profile/`. Have your old resume and GitHub username ready. This takes a while; that is
   the point.
3. Tell it: **"Apply to <job link>."** It writes the resume, shows it to you, and applies.

When a site shows a captcha or needs a login, the agent asks you. Watch or help with `repose browser` on your
laptop.

## Automatic applications

Every new matching role on Job Alerts can start the agent on its own.

1. On your laptop, store the webhook signing secret from the Job Alerts dashboard (it starts with `whsec_`):

   ```
   repose secrets set JOBALERTS_SIGNING_SECRET
   ```

2. Add the trigger:

   ```
   repose triggers add apply --route jobalerts \
     --gate ./triggers/verify-jobalerts.sh \
     --prompt-file triggers/apply.md \
     --dedupe json:id --concurrency 1 --timeout 4h
   ```

3. Paste the URL it prints into a new endpoint on the Job Alerts dashboard. Give the endpoint a filter, for
   example `track=swe&level=intern`, so only roles you would take start a run. Each run costs agent usage.

See what ran with `repose triggers runs`. Watch a run with `repose attach <project> t-apply`.

## Files

- `profile/`: your background, filled in by onboarding
- `applications/`: one folder per job (posting, resume, notes) and `log.md`
- `.claude/skills/`: the onboarding and apply instructions
- `template/` and `scripts/`: the resume layout and the PDF builder
- `triggers/`: the automatic-application prompt and signature check
