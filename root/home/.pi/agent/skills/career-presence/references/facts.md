# Canonical facts -- source of truth for all five surfaces

Verified against live surfaces + repos: 2026-12-14. When a fact changes,
update HERE first, then propagate via the carries-matrix.

## Identity

- Name: Nate Stott, pronouns he/him
- Email: nate.stott@pm.me
- Phone: +1 (801) 708-3373
- GitHub: funkybooboo
- LinkedIn vanity: nate-stott1
- Site: natestott.net (CNAME on funkybooboo.github.io)
- Location: UNRESOLVED -- resume says "Logan, Utah"; LinkedIn open-to-work
  says "Lehi, UT +3 more"; the Domo/Progress role is "American Fork,
  Utah". Ask the operator before touching any location text.

## Employment timeline (canonical)

- Software Engineer II, Progress Software, American Fork UT --
  Sep 2026 - Present. Promoted after Progress Software's acquisition of
  Domo; same data core team; building the query engine that runs the
  Domo platform; Java/C++/Go; DataSet ingestion, query execution, data
  transformation; owns work end-to-end with increased autonomy.
- Software Engineer I, Domo -- Apr 2026 - Sep 2026. Data core (the query
  engine); CRIs across Adrenaline DataFlow, custom DB internals,
  multi-service call stacks; Debezium CDC pipelines; customer support
  calls; Domopalooza.
- Software Engineer Intern, Domo -- Sep 2025 - Apr 2026. Led a team of 3
  interns; production Java/C++/Go; connectors to BigQuery, Snowflake,
  Redshift, Databricks (OAuth, schema mapping, cursor pagination); TDD.
- Graduate Teaching Assistant (Intro to Software Engineering), Utah State
  University -- Aug 2025 - Apr 2026. TA of the Year 2025 nominee.
- Junior Software Engineer, Provider Resources Inc -- earlier. TDD adoption
  (coverage 40% -> 85%); Docker containerization (deploy 2 hours ->
  15 minutes); workflow automation.

PRESENTATION NOTE: the resume folds intern+SWE I into one cventry
("Software Engineer I, Sep 2025 - Sep 2026, promoted from Software
Engineer Intern"). That is an intentional resume convention; the
underlying facts stay the split dates above. Do not "fix" one to match
the other without the operator's say-so.

## Education

- M.S. Computer Science (AI specialization), Utah State University,
  2025 - Present. All coursework complete; thesis in progress: khem,
  a prebiotic chemistry simulator in Rust.
- B.S. Computer Science, Utah State University, 2021 - 2024. Honors,
  3.8+ GPA. Undergraduate Researcher of the Year nominee 2024.

## Publications

- IEEE: EV charging systems
- ACM: AI in CS education

## Headline / tagline split (deliberate)

- LinkedIn headline = SEARCH KEYWORDS (feeds LinkedIn recruiter search):
  "Software Engineer | Backend Developer | Data Engineer | Machine
  Learning Engineer | Cloud Engineer | Full Stack Developer" (curated
  2026-12-14: every keyword is a role the operator would say yes to;
  QA/Security/Research Scientist/Frontend were dropped as noise).
- Site tagline / resume position = BRAND: "Software Engineer | Computer
  Scientist" (resume renders it with a \cdotp separator).

## Featured projects (canonical set + order)

1. Artisan Commerce -- serverless artisan e-commerce; SvelteKit + Hono on
   Cloudflare Workers; D1/R2 adapter pattern, no vendor lock-in; TDD
   (Vitest + Playwright) targeting 85%+ coverage; under $5/month.
2. OpenHaven -- multi-cloud personal-infrastructure orchestrator;
   75-85% cost savings ($5-10/month vs $40-65/month SaaS); Keycloak SSO,
   Nextcloud, Mailcow, Gitea, Vaultwarden, WireGuard, Ollama.
3. Erledigen -- full-stack task manager (TeuxDeux-inspired); TS monorepo,
   SvelteKit (Svelte 5) + Bun; real-time WebSocket sync; OpenAPI + Zod.
   RENAMED: formerly "Alle" (repo renamed); never use the old name.
4. khem -- the M.S. thesis: prebiotic chemistry simulator in pure Rust,
   zero dependencies; Boltzmann bond formation, VSEPR geometry; K1-K5
   gate ladder (K1 passed in 2D; 3D port landed 2026-09-08).
5. lazyrts -- terminal RTS game in Zig with libvaxis; 10 Hz tick loop,
   A-star, no heap in the hot path.
6. stdlib -- standard library from first principles in Rust, no
   third-party dependencies.
7. nateos -- monolithic OS from scratch: x86 assembly + C, bootloader,
   kernel, scheduling, interrupts, memory management.
8. lazycsv -- terminal UI for CSV files, vim-style navigation.
9. insighthub -- RAG platform for building/comparing retrieval pipelines.
10. dotfiles -- declarative idempotent migration system, 150+ migrations,
    7-tier install policy, dual-architecture (x86_64 + aarch64). Public
    phrasing stays "150+" (rounded, deliberate).

RETIRED from featured lists (do not reintroduce without the operator):
rylee (chess engine), homelab (described in general terms only).

## Metrics allowed in public text (nothing else)

- Domo/Progress pipelines process 10M+ records daily (GitHub README only)
- PRI: coverage 40% -> 85%; deploy time 2 hours -> 15 minutes
- OpenHaven: 75-85% savings, $5-10/month vs $40-65/month
- dotfiles: 150+ migrations
- Nominee (never "winner"): TA of the Year 2025; Undergraduate Researcher
  of the Year 2024
- GPA: 3.8+ honors

## Carries-matrix (which surface carries which fact)

| Fact | LinkedIn | Site | GH README | Resume |
|---|---|---|---|---|
| Current title/employer | About + Experience + headline keywords | about.md + index.md | top line | cvparagraph + cventry |
| Full timeline | Experience section | about.md (Experience) | condensed | cventrys |
| Headline/tagline | headline (keywords) | index.md tagline (brand) | tagline line | \position{} |
| Education + thesis | Education section | about.md | Education section | cventrys |
| Publications | About/Experience bullets | about.md | About | education bullets |
| Featured projects | About text + Featured section | about.md + _projects/ | Featured Projects | cventrys (subset) |
| Contact | profile contact panel | contact.md | links line | \email/\mobile |
| Links to other surfaces | (website field) | contact.md links all | links line | \homepage/\github |

## Known open items

- LinkedIn About + Featured + Experience: stale (pre-acquisition
  "Associate Software Engineer at Domo"; featured rylee/alle/homelab) --
  sync pass pending.
- Location wording unresolved (see Identity).
