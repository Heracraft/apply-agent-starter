---
name: onboarding
description: Interview a new user and build their profile (evidence records, form answers, targets) so the apply skill can tailor resumes and fill applications for them. Use when profile/ is empty or thin, when the user says "set me up", "onboard me", "interview me", or adds new experience to record.
---

# Onboarding

The apply skill is only as good as `profile/`. Every resume line and form answer comes from
it, so this interview is the most important thing the agent does. Take the time it needs.
One long session is normal; two is fine.

## What you produce

| File | What it holds |
|---|---|
| `profile/about.md` | Name, contact line, school, degree, expected graduation month and year, GPA if they want it shown, city |
| `profile/form-answers.md` | Every answer an application form asks that is not on the resume (see step 4) |
| `profile/targets.md` | Roles, locations, companies and deal-breakers they care about |
| `profile/evidence/<slug>.md` | One record per job, internship, project, course, club, award or skill area |

Each evidence record uses this shape:

```markdown
# <What it is, in a few words>

- **type:** job | internship | project | course | club | award | skill
- **when:** Month Year to Month Year (or "ongoing")
- **role and scope:** solo, led N people, one of N contributors, coursework
- **links:** repo, live site, demo, write-up

## Facts
- One fact per line, specific: what they did, with what tools, for whom, what changed.
- Numbers only when they told you the number or a source shows it. Write where it came from.

## Good resume lines
- Two to four one-sentence lines in past tense, each naming the tool inside the sentence.

## Limits
- What not to claim: things a teammate did, results nobody measured, tools only touched once.
```

## 1. Collect what already exists

Ask for everything at once, then gather it all before the first interview question.

**Files and links:** an old resume (PDF or text), LinkedIn URL, live sites, portfolios, write-ups,
transcripts or course lists, and anything else they are proud of.

**GitHub, in depth.**

- Ask whether they are on a repose machine. On one, `gh` is usually signed in already (their laptop login
  is copied over, or a `GH_TOKEN` secret is set). Check with `gh auth status`.
- If it is not signed in, ask them to sign in: on a repose machine, `repose secrets set GH_TOKEN` on their
  laptop with a token that can read their repositories; anywhere else, `gh auth login`. Private repositories
  often hold their best work, so it is worth the minute.
- List everything: `gh repo list <user> --limit 200 --json name,description,isPrivate,isFork,pushedAt,primaryLanguage`,
  plus organizations they belong to (`gh api user/orgs`) and their pull requests to other projects
  (`gh search prs --author <user> --limit 100`).
- Comb it with sub-agents in parallel, one per repository or small group of repositories. Each reads the
  README, the languages, the commit history by this user, open and merged pull requests, issues, releases,
  CI files and deploy configs, and returns a draft evidence record in the shape above with links to the
  commits or files behind each fact. Skip forks they never committed to.

**Other platforms where they have a record.** Ask: "Where else is your work visible? Anything where you have a
track record?" Prompt with examples that fit them, for instance:

- research: Google Scholar, ORCID, arXiv, Semantic Scholar, a lab page, conference talks
- competitions: Kaggle, Devpost, LeetCode, Codeforces, CTFtime, Advent of Code
- building in public: personal site, blog, Medium or Substack, YouTube, Product Hunt, App Store or Play Store
  listings, npm, PyPI, crates.io, Hugging Face, Docker Hub
- design and other fields: Dribbble, Behance, Figma Community, a portfolio site

For each one they name, send a sub-agent to read the public profile (its API if it has one, the pages
otherwise), pull out what is checkable (papers and citations, ranks and medals, packages and download counts,
shipped apps, talks), and draft records that cite the page for every fact.

**Teach yourself each new source.** The first time you pull from a platform, write what worked into a small
skill, `.claude/skills/source-<platform>/SKILL.md`: the URLs or API calls that return their data, what fields
matter, rate limits, and what to record. Later refreshes reuse it instead of working it out again. When you
learn something that would make this onboarding better (a question that surfaced hidden work, a source worth
asking about), add it to this file.

Draft records from all of this first, so the interview fills gaps instead of starting from zero. Show the user
the list of drafts and ask what is missing before you begin.

## 2. Interview, entry by entry

Go through each job, project and activity one at a time. For each, ask until you can write the
record. Ask two or three questions per message, not ten, and wait for answers.

Questions that get real answers:

- "Walk me through what you actually did there, day to day."
- "What did you build or change? What did it look like before and after?"
- "Which languages, frameworks, services and tools did you use yourself?"
- "Who else worked on it, and which part was yours?"
- "Did anything get faster, cheaper, bigger, or fixed? Do you know the number, or is it a guess?"
- "What broke, and how did you figure it out?"
- "Who used it? Did anyone outside the team rely on it?"
- "Is there a link I can look at?"

Rules for the interviewer:

- **Do not lead.** Ask "Which tools did you use?" not "Did you use Kubernetes?". A leading question
  invites a yes they cannot back up in an interview.
- **Push for specifics.** "I worked on the backend" is not a fact. Ask what endpoint, what database,
  what changed. Keep asking until the sentence could only be about them.
- **Separate theirs from the team's.** A product's features are context, not their accomplishment,
  unless they built that part. Code they wrote with an AI coding agent counts as theirs.
- **Never invent a number.** If they guess, write the guess as a guess or leave it out.
- **Read back.** After each entry, show the draft record and ask "Anything wrong or missing?"
- **Hunt for hidden experience.** Ask about classes with big projects, hackathons, teaching or tutoring,
  clubs, research, freelance work, open-source pull requests, side projects that never shipped, and
  jobs outside tech. People leave out their best material because they think it does not count.

## 3. Skills sweep

After the entries, list every tool that appears in the records and ask: "Anything you use regularly
that is not on this list?" Add only what they can point to a use of. Everyday tools (Microsoft
Office, Google Workspace, Slack, Zoom) can be listed without a record.

## 4. Form answers

Application forms ask the same questions over and over. Get each answer once and write it to
`profile/form-answers.md`:

- Legal name, preferred name, pronouns
- Email, phone, street address, city, state, ZIP
- School, degree, major, expected graduation (month and year), GPA
- Authorized to work in the country? Need sponsorship now? In the future? Visa type if any
- Willing to relocate? Which cities? In office how many days a week?
- Available start date and dates for the internship; full-time or part-time
- Hourly or salary expectation (a number)
- How they want demographic questions answered (answer, or decline to self-identify)
- Veteran status, disability status
- Ever worked at a company before (default No), relatives at the company (default No),
  non-compete or NDA (default No), government employment (default No)
- "How did you hear about us" default
- A short "something I built that I'm proud of" with a link
- Accounts: which job-site accounts already exist (Workday tenants, iCIMS, Greenhouse MyGreenhouse),
  and whether the browser can sign in with their Google account

Write answers exactly as they gave them. Mark anything they want asked each time.

## 5. Targets

Write `profile/targets.md`: role types (SWE, data, ML, product, quant...), seniority (internship,
new grad), locations or remote, companies to prioritize, companies or industries to skip, and hard
limits (sponsorship, minimum pay, start dates). Note any rule they give you in their own words, for
example "graduation windows a year early are fine".

## 6. Finish

- Show a one-screen summary: number of records by type, the form answers, the targets.
- Build one sample resume with the apply skill's template for a role they pick, so they see the result.
- Tell them how to apply to a link ("apply to <link>") and how to turn on automatic applications
  (README, "Automatic applications").

Come back to this skill whenever they get a new job, finish a project or take a course: add the record
the same way.
