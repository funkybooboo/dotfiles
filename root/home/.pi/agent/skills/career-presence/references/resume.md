# Resume (funkybooboo/resume, ~/Projects/resume)

Awesome-CV LaTeX; resume.pdf is COMMITTED to the repo (recruiters fetch
the raw PDF from GitHub -- the PDF in main IS the published resume).

## Build path (tectonic is broken, use XeLaTeX)

    cd ~/Projects/resume && make xelatex    # runs xelatex twice

- XeLaTeX comes from TeX Live (dotfiles migration 000231-texlive).
- tectonic CANNOT build awesome-cv: it crashes on fontawesome5's
  virtual-font machinery (`free(): invalid pointer`). The Makefile's
  `tectonic` target exists only to print this error. Never try tectonic.
- After a successful build: `make clean` to drop the aux/log artifacts,
  but KEEP resume.pdf -- it gets committed.
- Commit tex + pdf together in one commit ("... ; rebuild PDF" is the
  repo's existing commit style).

## Content structure (resume.tex)

- \name / \position / \address / \mobile / \email / \homepage -- identity
  block; \position is the brand tagline (see facts.md), NOT the LinkedIn
  keyword headline.
- cvparagraph -- the short narrative summary (mirrors site about.md's
  first paragraph).
- cvsection{Skills} -- the skills matrix.
- cvsection{Experience} -- cventrys. NOTE: the intern+SWE I fold is an
  intentional resume convention (see facts.md PRESENTATION NOTE); the
  underlying dates are the split ones in facts.md.
- Education entries name the thesis (khem).

## Rules

- Never invent a metric; the allowed set lives in facts.md.
- Cover letters do NOT belong in this repo (the old cover_letter.txt is
  being removed 2026-12-14; do not recreate per-application letters
  here). Draft them outside the repo.
- The PDF must be rebuilt and committed in the same change as the tex
  edit -- never commit a tex edit without its PDF, or vice versa.
