---
name: apply
description: Find a role, check it fits, write a one-page resume tailored to that posting from profile/, review it, fill and submit the application in the browser, and log it. Use when the user pastes a job link, says "apply to ...", asks to find roles, or when a trigger hands over a Job Alerts webhook event.
---

# Apply

Everything comes from `profile/`. If it is empty, run the onboarding skill first.

## 1. Get the posting

- **A link:** open it. Career pages often block plain fetchers; use `curl -sSL -A "Mozilla/5.0"`
  or the browser. Greenhouse jobs read cleanly from
  `https://boards-api.greenhouse.io/v1/boards/<board>/jobs/<id>?questions=true` (this also lists the
  form's questions), Ashby from `https://api.ashbyhq.com/posting-api/job-board/<org>`, Workday from
  `https://<tenant>.wd<N>.myworkdayjobs.com/wday/cxs/<tenant>/<site>/job/<path>`.
- **A Job Alerts event:** the role object is in `data.role`; `employer_url` or `apply_url` leads to
  the real posting. Read the real posting, not only the summary.
- **Finding roles:** the Job Alerts API needs no key for search:
  `curl -s "https://recruiting.herakraft.co/api/v1/roles?track=swe&level=intern&limit=20"`.
  Filters match the site (`track`, `level`, `q`, `group`, `country`); each role has `eligibility`
  (sponsorship, citizenship, clearance) and `education` (graduation window). MCP server:
  `https://recruiting.herakraft.co/mcp`. Docs: `https://recruiting.herakraft.co/llms.txt`.

Save the posting text to `applications/<company>-<role>-<mon>-<day>/posting.md`.

## 2. Check fit

Quote the posting's graduation and work-authorization lines. Skip only for a hard limit in
`profile/targets.md` or `profile/form-answers.md` (for example "no sponsorship now or in the future"
when they need sponsorship, citizenship or clearance, wrong country), or a role far outside their
targets. Follow any rule the user wrote in their own words in targets.md. Also skip a role already in
`applications/log.md`. When you skip, tell the user in one line why.

## 3. Map the posting

Write `keywords.md` in the folder: one row per requirement (split lists on commas), whether it is
required or preferred, and which `profile/evidence/` record proves it, or "gap". Before calling
anything a gap, search all of `profile/` and the user's GitHub. Ask the user about real gaps in ONE
early batch of questions (see "Reaching the user"), and write their answers into a record before
using them.

## 4. Write the resume

Copy `template/resume.html` into the folder and fill it:

- Keep only entries and lines that prove something this posting asks for. Order sections by relevance.
- One sentence per bullet, past tense, the tool named inside the sentence, a result or a reason.
- Use the posting's own words where they are true for the user.
- Every line traces to a record in `profile/evidence/`. Never state a skill, course, number or result
  the profile does not hold.
- No skills block, no objective, no photo. One page.

Build it: `scripts/build-resume.sh applications/<folder>/resume.html`. It must say `pages: 1`. Look at
the PDF as an image (`pdftoppm -r 70 -png`) and fix orphan words and overflow.

## 5. Review with three sub-agents in parallel

1. **Truth:** every sentence against `profile/evidence/`; flag anything the records do not support.
2. **AI-sounding writing:** "rather than / instead of" contrasts, colon reveals ("X: Y"), tails that
   explain why something matters ("which means", "so that", trailing "-ing"), lists of three for rhythm,
   em dashes, the same sentence shape on every line, buzzwords (leverage, robust, seamless, spearheaded).
3. **Readability:** could a recruiter with no tech background follow each line? One page, clean layout.

Apply their fixes by rewording only, then rebuild.

## 6. Apply in the browser

- Upload a copy named `Firstname Lastname Resume.pdf` (spaces, no underscores). No cover letter unless
  the form requires one.
- Answer every question from `profile/form-answers.md`. Answer truthfully even when the truth may
  screen the user out.
- Sign-in: open the apply page first. Use an existing session or "Use My Last Application" if offered,
  then "Sign in with Google". Ask for a password only when the page demands one, and store it as a
  secret (`repose-ask --secret NAME ...`), never in a file.
- Verification codes: read them from the email preview in Gmail search results without opening other
  mail.
- Captchas are the user's: leave the tab in front and ask them to solve it.
- Bring a tab to the front before clicking in it.

## 7. Log it

Add a row to `applications/log.md` (date, company, role, folder, result) only after a confirmation page.
Commit the folder and the log. Tell the user: applied, or why not.

## Reaching the user

Nobody may be watching. Use `repose-notify "message"` for news and `repose-notify --done "message"` when
finished. For a question, start `repose-ask --timeout 4h "question" > ask.out 2>&1; echo EXIT=$? >> ask.out`
in the background with a plain `&`, then check `ask.out` with foreground commands every few minutes until it
shows `EXIT=`. Never end your turn while waiting: in an automatic run, ending the turn ends the session.
Cancel a question you no longer need with `repose-ask --cancel`.
