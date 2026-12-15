# natestott.net (funkybooboo.github.io, ~/Projects/funkybooboo.github.io)

Jekyll + minima, custom domain via CNAME (natestott.net), deployed by
.github/workflows/jekyll.yml on every push to main. GitHub Actions builds
with the Gemfile's GitHub Pages gem set.

## Deploy + verify flow (no local Ruby!)

This host has NO Ruby -- `bundle exec jekyll serve` is NOT available.
The only verification path:

1. Edit files in ~/Projects/funkybooboo.github.io.
2. Commit; the operator says go; push to main.
3. The Actions run takes ~1-2 minutes. Verify:
   - gh run watch, or `gh run list --workflow jekyll.yml --limit 1`
   - then fetch the live URL and confirm the change rendered.

A push to main IS publication. Never push without the operator's "go".

Jekyll traps learned 2026-12-14/15:
- A post dated even minutes in the FUTURE is silently skipped
  (default future:false) and never appears -- always date behind
  current UTC, then verify the post URL actually returns 200.
- An unquoted colon+space inside a front-matter value (e.g. a long
  description) breaks the page: it deploys but 404s. Quote the value.
- Post URLs are category-prefixed /:categories/:year/:month/:day/:title.html
  (pull the href from the blog index rather than guessing the path).
- Verify CONTENT, not just the status code: grep the served HTML for a
  phrase from the new text.

## Structure

- index.md -- home: tagline ("Software Engineer | Computer Scientist") +
  one-paragraph intro (currently the "scalable data pipelines and cloud
  integrations" phrasing; facts.md's canonical blurb is the "query engine
  that runs the Domo platform" phrasing -- see the index/about wording
  item).
- about.md -- narrative About + Skills matrix + full Experience +
  Education. The canonical long-form surface.
- contact.md -- email, GitHub, LinkedIn, resume PDF link (links ALL the
  other surfaces; keep this page correct first).
- blog.md + _posts/ -- blog. Posts are dated content, not facts; do not
  retro-edit old posts without the operator.
- _projects/ + _config.yml collections -- the projects showcase.
- _config.yml -- title, description, header_pages, seo plugin.

## Sync rules

- about.md is the canonical NARRATIVE. The GitHub profile README mirrors
  its top sections; when about.md's facts change, offer to mirror.
- index.md, about.md, and the README share the intro paragraph: keep the
  wording identical across them or note the intentional difference in
  facts.md (see "Known open items").
- Never edit _site/ (generated, ignored).
- Jekyll front matter matters: keep layout/permalink lines intact.
