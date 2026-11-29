---
name: setup
description: Set up this repository for its user end to end - GitHub access, onboarding, and automatic applications through a repose trigger and a Job Alerts webhook - asking for each secret with repose-ask instead of making the user follow the README. Use the first time someone points you at this repository, or when they say "set this up", "do it for me", or "turn on automatic applications".
---

# Setup

## 0. Offer first

The first time a user points you at this repository, before anything else, say in a few lines what it does
and offer two paths:

> I can set this up for you: I will ask for the few things only you can give (two or three secrets you paste on
> the repose dashboard), then do the rest. Or you can follow the README yourself. Which do you want?

Ask with `repose-ask --options "do it for me,I'll do it myself" "..."` when they may be away, or in chat when
they are here. On "myself", point to the README and stop. On "do it for me", continue.

Secrets are always asked with `repose-ask --secret NAME "what it is and where to get it"`. The user pastes the
value on the dashboard or with `repose reply`; you never see it, never print it, and read it as `$NAME`.
Check whether one is already set with `[ -e /run/repose/secrets/NAME ]`.

## 1. Check the machine

- `repose-presence` answers, so this is a repose machine. If it does not exist, say this repository expects one
  and stop.
- Claude Code is logged in (you are running), `jq`, `curl`, `openssl` and Chromium are present.

## 2. GitHub access

`gh auth status`. If it is not signed in, or `gh repo list` misses private repositories the user says exist:

```
repose-ask --secret GH_TOKEN "A GitHub token so I can read your repositories for your profile. Create one at
https://github.com/settings/tokens?type=beta with read access to Contents and Metadata on all your repositories,
then paste it here."
```

## 3. Onboarding

Run the onboarding skill now, or later if the user prefers. Automatic applications work best after it, since
every run tailors from `profile/`.

## 4. A repose API token

Tokens need the user's login, so this is theirs to make:

```
repose-ask --secret REPOSE_TOKEN "A repose API token so I can create the trigger for you. On the repose dashboard
open Settings, API tokens, Create token. Scopes: read, triggers. Project: this one. Then paste it here."
```

Then find the project: `curl -s https://api.repose.run/v1/projects -H "Authorization: Bearer $REPOSE_TOKEN"`. A
token bound to one project lists only that project; keep its `id`.

## 5. The trigger

Create the trigger and its webhook route with the API (`POST /v1/projects/:id/triggers`, scope `triggers`). The
body mirrors the CLI's flags; the settings this repository needs are:

| Setting | Value |
|---|---|
| name | `apply` |
| route | `jobalerts` (a webhook route, answered by an agent) |
| prompt file | `triggers/apply.md` |
| working directory | this repository's absolute path |
| gate | `./triggers/verify-jobalerts.sh` |
| dedupe | `json:id` |
| concurrency | `1` |
| timeout | `4h` |

If a field name is refused, the `400` answer's `detail` names what it expected: fix the body and retry. Then
`GET /v1/projects/:id/triggers/apply` to confirm the stored settings and read the webhook URL
(`GET /v1/projects/:id/webhooks/jobalerts` also has it). The repose API page is
https://repose.run/docs/api.md and triggers are https://repose.run/docs/triggers.md.

## 6. Job Alerts

The Job Alerts API does not create webhook endpoints, so the user makes one; you hand them everything:

```
repose-ask --options "done" "On the Job Alerts dashboard (https://recruiting.herakraft.co/developers/dashboard),
open Webhooks, create an endpoint with URL <the trigger URL>, events role.created, and filter <their filter>.
Answer done when it is saved."
```

Build the filter from `profile/targets.md`, for example `track=swe&level=intern`, and say why it matters: each
delivered role starts a paid agent run. Then:

```
repose-ask --secret JOBALERTS_SIGNING_SECRET "The signing secret of the Job Alerts endpoint you just made (starts
with whsec_). It is on the endpoint's page."
```

## 7. Test

- Ask the user to press **Send test event** on the Job Alerts endpoint. The gate turns test events away on
  purpose, so the run list shows a skip with "test event received": that proves the route and the gate work.
- Optionally fire the trigger with a real role (`POST /v1/projects/:id/triggers/apply/fire` with a role event
  as the payload) to watch one full run.
- Read the runs with `GET /v1/projects/:id/trigger-runs`.

## 8. Report

Tell the user, in a few lines: what is set up, what each run will do, where to see runs (dashboard, Triggers
tab), how to pause it (the trigger's Off switch), and that captchas and logins will come to them as
notifications. Then `repose-notify --done "Automatic applications are on"`.
