---
name: linkedin-profile
description: >
  Edit the signed-in user's own LinkedIn profile through the Playwright
  browser extension (the automation chromium profile). Covers headline,
  About, experience, education, skills, projects. Triggers: linkedin,
  profile edit, headline, about section, experience section, education
  section, update my profile, resume fields, add project to profile.
---

# Editing my LinkedIn profile

The playwright MCP server (extension mode) drives the automation chromium
browser, which is signed in as me. Scope: my own profile only.

## Vanity URL

MY-VANITY = nate-stott1 -> https://www.linkedin.com/in/nate-stott1/
Confirm the signed-in session actually is this profile (check the page URL
before any edit).

## Safety rules

- Only touch https://www.linkedin.com/in/<MY-VANITY>/ and its /edit/ URLs.
- One action per browser tool call: snapshot -> act -> snapshot -> confirm.
  Never batch actions.
- Before any write, show me the exact text you intend to enter and wait
  for my "go". This is the seatbelt: every click is live.
- Never click Save/Submit without first stating what the form contains.
- Never invent an employer, title, or date. Ask when unsure.

## Known traps

- Company and school fields are typeaheads: type 3+ chars, wait ~800ms,
  then click the matching option in the listbox. Do not press Enter blindly.
- Dates are two <select>s (month name, year). Select by visible label.
- Save stays disabled until every required field (marked * below) is
  filled. If it is disabled after a fill, snapshot and find what is
  missing; do not retry the same click.
- Headline and About are contenteditable DIVs, not inputs. Plain text
  works; formatting is not preserved.
- The "Add profile section" dropdown re-renders after each click; snapshot
  between steps.
- A new project entry often needs at minimum project name, associated
  with, and one skill before Submit enables.
- LinkedIn snapshots are enormous. Prefer browser_find on a snapshot you
  already have over re-snapshotting the whole page.

## Content limits

- Headline: 220 chars max. About: 2600 chars max.

## Edit pages and field map

From the linkedin-profile-mcp project docs. Field indexes are the nth
visible input on the page and may shift when LinkedIn changes the form
layout; verify against the snapshot, not the index.

### Intro: /in/{vanity}/edit/intro

| # | Field | Tag | Label | Notes |
|---|-------|-----|-------|-------|
| 0 | first_name | INPUT | First name* | |
| 1 | last_name | INPUT | Last name* | |
| 2 | additional_name | INPUT | Additional name | Middle/maiden name |
| 3 | pronouns | SELECT | Pronouns | He/Him, She/Her, etc. |
| 4 | headline | DIV | Headline | contenteditable |
| 5 | position | SELECT | Position* | Current job position |
| 6 | industry | INPUT | Industry* | Free text |
| 7 | school | SELECT | School* | Typeahead |
| 8 | country | INPUT | Country/Region* | |
| 9 | city | INPUT | City | |

### About: /in/{vanity}/edit/forms/summary/new/

| # | Field | Tag | Label | Notes |
|---|-------|-----|-------|-------|
| 0 | about | DIV | About | contenteditable |

### Experience (new): /in/{vanity}/edit/forms/position/new/

| # | Field | Tag | Label | Notes |
|---|-------|-----|-------|-------|
| 0 | title | INPUT | Title | |
| 1 | employment_type | SELECT | Employment type | Full-time etc. |
| 2 | company | INPUT | Company | Typeahead |
| 3 | start_month | SELECT | Start month | Month dropdown |
| 4 | start_year | SELECT | Start year* | Year dropdown |
| 5 | end_month | SELECT | End month | Empty = current |
| 6 | end_year | SELECT | End year | Empty = current |
| 7 | location | INPUT | Location | City, Country |
| 8 | location_type | SELECT | Location type | On-site, Hybrid, Remote |
| 9 | description | DIV | Description | contenteditable |

### Education (new): /in/{vanity}/edit/forms/education/new/

| # | Field | Tag | Label | Notes |
|---|-------|-----|-------|-------|
| 0 | school | INPUT | School* | Typeahead |
| 1 | degree | INPUT | Degree | |
| 2 | field_of_study | INPUT | Field of study | |
| 3 | start_month | SELECT | Start month | |
| 4 | start_year | SELECT | Start year | |
| 5 | end_month | SELECT | End month | |
| 6 | end_year | SELECT | End year | |
| 7 | grade | INPUT | Grade | |
| 8 | activities | TEXTAREA | Activities | |
| 9 | description | TEXTAREA | Description | |

### Projects (new): /in/{vanity}/edit/forms/project/new/

| # | Field | Tag | Label | Notes |
|---|-------|-----|-------|-------|
| 0 | project_name | INPUT | Project name* | |
| 1 | description | TEXTAREA | Description | |
| 2 | start_month | SELECT | Start month | |
| 3 | start_year | SELECT | Start year | |
| 4 | end_month | SELECT | End month | |
| 5 | end_year | SELECT | End year | |
| 6 | currently_working | CHECKBOX | Currently working on this | |
| 7 | project_url | INPUT | Project URL | Repo, site, demo |
| 8 | associated_with | INPUT | Associated with | Organization |
| 9 | contributors | INPUT | Contributors | |
| 10 | skills_used | INPUT | Skills used | Comma-separated |

Other achievement pages use the same pattern:
/in/{vanity}/edit/forms/achievement/{type}/new/ with type in project,
publication, patent, course, test_score, language, organisation,
honor_award.

Fields marked * are required by LinkedIn.
