# MLody book class

`mlody-book` is the reusable book-level layer for MLody publications. It owns
the Kaobook layout, chapter presentation, title page, target selection, and book
assets. The Kaobook-independent visual language and code styles live in the
sibling `common/latex/mlody` directory so they can also be used by a future
`mlody-report` class.

Expose both directories through `TEXINPUTS` and compile with LuaLaTeX:

```tex
\documentclass[
  mode=online,
  chapter-banners=true,
  chapter-bibliographies=automatic,
  fontsize=10pt,
  secnumdepth=2
]{mlody-book}

\title{A MLody Book}
\author{Maurizio Vitale}

\begin{document}
\frontmatter
\makemlodytitle
\mainmatter
\chapter{Introduction}
\end{document}
```

## Class options

- `mode=auto|print|online` selects the Kaobook page mode. `auto` treats a job
  name containing `online` as online output.
- `chapter-banners=auto|true|false` controls chapter artwork. `auto` disables
  artwork when `MLODY_DRAFT=1`.
- `chapter-bibliographies=manual|automatic` controls bibliography scope. The
  default, `manual`, leaves refsections and bibliography placement to the
  document. `automatic` opens a refsection for each unstarred main-matter or
  appendix chapter and prints that chapter's `References` before the next
  chapter, front/backmatter transition, or end of the document. Starred and
  frontmatter chapters do not open refsections. Bibliography databases remain
  document-owned and must be registered globally with `\addbibresource`.
- `asset-root=auto|PATH` overrides the bundled image directory.
- Other options are forwarded to `kaobook`.

## Public interfaces

- `\mlodybooksetup{tagline=...,title-banner=...,signature=...}` customizes the
  title page. `signature=auto` uses the bundled signature only for
  `Maurizio Vitale`; other authors are rendered as text.
- `\mlodybookpart{TITLE}{QUALIFIER}{DESCRIPTION}` creates a numbered part with a
  concise TOC entry and a structured opening page. The qualifier appears in
  parentheses below the title; the italic description follows on a separate
  line.
- `\DeclareMlodyBookChapter{LABEL}{FILE}` and
  `\DeclareMlodyBookAppendix{LABEL}{FILE}` register partial-build targets.
- `\SelectMlodyBookTargetFromEnvironment` reads `MLODY_TARGET`.
- `\RenderMlodyBookTarget` renders the selected chapter or appendix.
- `mlody-command.sty` is optional; load it only in documents that render cached
  MLody command examples.

Existing Kaobook documents can load `mlody-book-legacy.sty` while migrating. The
Score keeps its original paths as compatibility adapters, but new consumers
should import only from `common/latex`.
