# Canonical facts -- source of truth for all five surfaces

Rewritten 2026-12-14 after the greenfield story session. Verified against live
surfaces + repos. When a fact changes, update HERE first, then propagate via
the carries-matrix. All approved wording lives in the sync-pass commit
messages of Dec 2026; this file records the facts behind it.

## Identity

- Name: Nate Stott, pronouns he/him
- Email: nate.stott@pm.me
- Phone: +1 (801) 708-3373
- GitHub: funkybooboo
- LinkedIn vanity: nate-stott1
- Site: natestott.net (CNAME on funkybooboo.github.io)
- ADVERTISED location: American Fork, Utah (all surfaces). PRIVATE truth:
  lives in Orem; never written anywhere public.
- Brand tagline (site + resume \position): "Software Engineer | Computer
  Scientist". LinkedIn headline: operator keeps it a broad keyword list on
  purpose (search index) -- DO NOT TOUCH without an explicit new decision.

## Employment timeline (canonical, operator-corrected 2026-12-14)

- Software Engineer II, Progress Software, American Fork UT --
  Sep 2026 - Present. NOT a promotion: the title changed when Progress
  Software acquired Domo. Same data core team, same work. Focus: real-time
  data ingestion via CDC (Debezium), plus DataSet ingestion / query
  execution / data transformation across Java, C++, and Go services,
  owning features end to end.
- Associate Software Engineer, Domo -- Apr 2026 - Sep 2026. (Earlier
  surfaces wrongly said "Software Engineer I"; corrected everywhere
  2026-12-14.) Data core work; CDC pipelines; CRIs across Adrenaline
  DataFlow, custom DB internals, multi-service call stacks; customer
  support calls; Domopalooza.
- Software Engineer Intern, Domo -- Sep 2025 - Apr 2026. Led a team of 3
  interns; production Java/C++/Go; connectors to BigQuery, Snowflake,
  Redshift, Databricks (OAuth, schema mapping, cursor pagination); TDD.
- Graduate Teaching Assistant, USU -- Aug 2025 - Apr 2026. CS5110
  (Multi-Agent Systems) + CS3450 (Intro to Software Engineering).
  95% student satisfaction (existing claim, kept). TA of the Year 2025
  nominee. LinkedIn TA entry carries no description (empty by design).
- Junior Software Engineer, Provider Resources Inc, Erie PA (remote) --
  Oct 2024 - Sep 2025. TDD adoption 40->85%; Docker deploys 2h->15min;
  Azure DevOps->GitHub CI/CD (builds -35%); n8n workflow automation;
  .NET/React internal apps (8 features).
- Earlier: ASPIRE Research Center intern (Jul-Dec 2024, OCPP/EV research,
  IEEE paper); iFIT full-stack intern (May-Aug 2024). Both truthfully
  listed on LinkedIn; the resume omits them (intentional tailoring).

PRESENTATION NOTE: the resume folds intern+associate into one cventry
("Associate Software Engineer, Sep 2025 - Sep 2026") with the conversion
explained in the last bullet. LinkedIn carries the split entries. Both are
intentional; do not "fix" either.

## Education (operator-corrected 2026-12-14)

- M.S. Computer Science, USU -- Aug 2025 - Jul 2027, PLAN C (coursework
  only, NO thesis). NOT "all coursework complete" (classes run through
  summer 2027). Coursework: machine learning, high-performance computing
  (time on University of Utah supercomputers), data mining. There is no
  "AI Specialization" wording anymore.
- B.S. Computer Science, USU -- Aug 2021 - Dec 2024. Honors, 3.8+ GPA.
  Undergraduate Researcher of the Year nominee 2024. Free Software and
  Linux Club.
- khem is NOT the thesis. It is a personal project built for fun. The khem
  repo itself has no thesis references; the thesis framing existed only on
  the four surfaces and was purged 2026-12-14. Never reintroduce it.

## Publications (both on LinkedIn Publications section, kept)

- IEEE, Aug 2024: Electric Vehicle Charger Reservation Service (LSTM +
  OCPP, deployed at USU's EVR facility).
- ACM Learning@Scale, Apr 2024: Comparing Feedback from Large Language
  Models and Instructors.

## Featured projects -- by REAL time invested (commit counts, verified)

Tier 1 (lead with these): erledigen 257, lazycsv 185 (5 stars), khem 71,
8bit-computer 87, homelab 379, dotfiles 961 (described as "150+ migrations",
rounded deliberately).
Tier 2 (keep, secondary): artisan-commerce 18, lazyrts 22, insighthub 206
(older).
Tier 3 (paused, not abandoned -- operator plans to continue): openhaven 4,
stdlib 2, nateos 5, sunfarm 11, and the rest.
rylee: a GROUP project from the ML course (repo is a fork). Reframed as
coursework on the site page 2026-12-14; never present as solo work.
Project name casing matches repo style: Erledigen, lazycsv, khem,
8bit-computer, OpenHaven.
Resume Projects (tailored set): erledigen, lazycsv, khem, homelab
(homelab dated 2026 - Present per repo creation date).

## Metrics allowed in public text (nothing else)

- PRI: coverage 40->85%; deploy 2h->15min; builds -35%
- TA: 95% student satisfaction
- lazycsv: "opens 10GB CSVs instantly" (capability claim, not a benchmark)
- OpenHaven cost math only if it returns to featured: 75-85% savings
- dotfiles: 150+ migrations
- Nominee (never "winner"): TA of the Year 2025, UG Researcher of the Year 2024
- GPA: 3.8+ honors
- CUT 2026-12-14 by operator decision: "processing 10M+ records daily"
  (unverified). Do not reintroduce.

## Public vs private (standing disclosure policy)

PUBLIC: current role + work (CDC/ingestion), education + Summer 2027,
publications, nominations, personal projects, OSS participation + licenses,
American Fork, contact links, "working with good people on software that
lasts".
PRIVATE (facts.md only, NEVER on a surface): the continuous job hunt /
always-interviewing strategy; open-to-work flag details (recruiters-only
channel carries that signal instead); Orem residence; the long-term
ambition (own contracting/OSS-support shop); salary and fit criteria;
opinions about employers; rylee group-project backstory details; reasons
behind the announcement-post deletion.

## Voice rules (human, not AI)

- First person, plain, contractions on LinkedIn/site/README; none on the
  resume.
- BANNED: spanning, covering, leveraging, "engaging with", showcasing,
  "translating X into Y", deep dives, passionate, delve, robust, seamless,
  rigorously, "Architected ... solutions", puffery like "exceeding
  traditional TA responsibilities".
- Never advertise a negation ("less oversight from senior engineers").
- No rule-of-three flourishes; no "advocate" more than once across all
  surfaces (it lives on the resume only).
- Specifics beat adjectives ("opens 10GB CSVs instantly" not "highly
  performant"). Vary sentence length; fragments sparingly.
- Existing human phrasing to keep: "Same team, same code", "blazingly
  fast" (Rust in-joke), "Paused, not abandoned".
- ASCII in all agent-written text; em dashes as "--" where a file's
  existing style doesn't already use real dashes.

## Carries-matrix (which surface carries which fact)

| Fact | LinkedIn | Site | GH README | Resume |
|---|---|---|---|---|
| Current title/employer | About + Experience SWE II entry | about.md + index.md intro | intro line | Summary + cventry |
| Title arc (intern -> associate -> SWE II at acquisition) | About + split entries | about.md Experience | not told | folded cventry + conversion bullet |
| Education + Summer 2027 | Education section | about.md Education | intro line | cventrys |
| Publications | Publications section (exists) | about.md Publications | intro line | education bullet |
| Nominations | Honors section (added 2026-12-14) | about.md | intro line | education/TA bullets |
| Featured projects | About text | _projects/ pages | "Things I've built" + "Currently" | cventrys (4 tailored) |
| Contact | profile panel + About links | contact.md | links line | header |
| Links to other surfaces | About links | contact.md | links line | \homepage/\github |

## History of this sync (2026-12-14)

All four surfaces were rewritten to this story. Purged everywhere:
"promoted" phrasing (title change, not promotion), "all coursework
complete", thesis/khem-as-thesis, "(AI Specialization)", Logan-as-residence,
the pipelines-vs-query-engine wobble (replaced by real-time ingestion via
CDC), "Associate Software Engineer at Domo" About opener, rylee/alle/
homelab-as-featured on LinkedIn, 10M+ metric, trophies + visitor counter on
README. Deleted the "promoted to SWE II" announcement post. Honors section
added. khem repo needed no changes (already thesis-free).
