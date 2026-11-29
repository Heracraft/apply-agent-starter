# apply-agent-starter

An AI agent that applies to internships and new-grad jobs for you. It learns your background once,
then writes a one-page resume for each job and fills in the application.

## What you need

- A [repose](https://repose.run) machine with Claude Code logged in
- Optional: a [Job Alerts](https://recruiting.herakraft.co/developers) Realtime plan, to apply to new roles
  automatically

## Let the agent do it

Point your agent at this repository and it offers to set everything up for you. It asks for the few things
only you can give (secrets you paste on the repose dashboard) and does the rest. The steps below are the
manual way.

## Start

1. Put this repository on your repose machine and open Claude Code in it. If your GitHub is private, add a
   `GH_TOKEN` secret first (project **Config** tab, **Secrets**, **Add secret**) so onboarding can read your repos.
2. Tell it: **"Run the onboarding skill."** It interviews you about your jobs, projects and classes and
   saves everything in `profile/`. Have your old resume and GitHub username ready. This takes a while; that is
   the point.
3. Tell it: **"Apply to <job link>."** It writes the resume, shows it to you, and applies.

When a site shows a captcha or needs a login, the agent asks you. Open your project on the repose dashboard and
go to **Browser** to watch it live and take over.

## Automatic applications

Every new matching role on Job Alerts can start the agent on its own. All of this happens on the repose
dashboard and the Job Alerts dashboard.

**1. Create the webhook endpoint on Job Alerts.** On the [Job Alerts dashboard](https://recruiting.herakraft.co/developers/dashboard),
open Webhooks and start a new endpoint. Give it a filter, for example `track=swe&level=intern`, so only roles you
would take start a run (each run costs agent usage). Copy the signing secret it shows (it starts with `whsec_`).
You will paste the URL in step 3.

**2. Save the secret on repose.** On the repose dashboard, open your project, go to the **Config** tab, and under
**Secrets** click **Add secret**. Name it `JOBALERTS_SIGNING_SECRET` and paste the `whsec_` value.

**3. Add the trigger.** Still in your project, open the **Triggers** tab and click **Add trigger**.

- Name: `apply`
- Fires on: **Webhook**, answered by **Start an agent**
- Prompt: paste the contents of [`triggers/apply.md`](triggers/apply.md)
- Under **More settings**:
  - Working directory: this repository's folder on the machine
  - Gate: `./triggers/verify-jobalerts.sh`
  - Dedupe key: `json:id`
  - Runs at once: `1`
  - Timeout: `4h`

Save it, open the trigger's row and click **Copy URL**. Back on Job Alerts, paste that URL into the endpoint from
step 1 and save. Use **Dry run** on the trigger's row to check the gate before real roles arrive.

Each run shows up in the trigger's row on the Triggers tab, with what the agent reported. When a run needs you (a
captcha, a login, a question), you get a notification and can answer from the dashboard.
## Files

- `profile/`: your background, filled in by onboarding
- `applications/`: one folder per job (posting, resume, notes) and `log.md`
- `.claude/skills/`: the onboarding and apply instructions
- `template/` and `scripts/`: the resume layout and the PDF builder
- `triggers/`: the automatic-application prompt and signature check
