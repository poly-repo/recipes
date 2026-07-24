# MLody book class

`mlody-book` is the reusable book-level layer for MLody publications. It owns
the Kaobook layout, chapter presentation, title page, target selection, and
book assets. The Kaobook-independent visual language and code styles live in
the sibling `common/latex/mlody` directory so they can also be used by a future
`mlody-report` class.

Expose both directories through `TEXINPUTS` and compile with LuaLaTeX:

```tex
\documentclass[
  mode=online,
  chapter-banners=true,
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

- `mode=auto|print|online` selects the Kaobook page mode. `auto` treats a
  job name containing `online` as online output.
- `chapter-banners=auto|true|false` controls chapter artwork. `auto` disables
  artwork when `MLODY_DRAFT=1`.
- `asset-root=auto|PATH` overrides the bundled image directory.
- Other options are forwarded to `kaobook`.

## Public interfaces

- `\mlodybooksetup{tagline=...,title-banner=...,signature=...}` customizes the
  title page. `signature=auto` uses the bundled signature only for
  `Maurizio Vitale`; other authors are rendered as text.
- `\DeclareMlodyBookChapter{LABEL}{FILE}` and
  `\DeclareMlodyBookAppendix{LABEL}{FILE}` register partial-build targets.
- `\SelectMlodyBookTargetFromEnvironment` reads `MLODY_TARGET`.
- `\RenderMlodyBookTarget` renders the selected chapter or appendix.
- `mlody-command.sty` is optional; load it only in documents that render
  cached MLody command examples.

Existing Kaobook documents can load `mlody-book-legacy.sty` while migrating.
The Score keeps its original paths as compatibility adapters, but new
consumers should import only from `common/latex`.
