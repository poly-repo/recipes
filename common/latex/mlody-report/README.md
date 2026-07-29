# MLody report class

`mlody-report` provides the MLody visual language and a metadata-rich report
title page for standalone LuaLaTeX documents and Org LaTeX exports. It is based
on Kaobook, but does not load the MLody book's chapter banners, target registry,
index, or book-specific title artwork. Report sections are numbered directly
(`1`, `1.1`, and so on), without a chapter-derived `0.` prefix. The table of
contents uses the same styled heading level as report sections.

Expose the report and shared MLody directories through `TEXINPUTS`:

```tex
\documentclass[mode=online]{mlody-report}

\title{Execution Plan Review}
\subtitle{Scheduling and materialization decisions}
\purpose{Explain the selected plan and the evidence required for acceptance.}
\author{Maurizio Vitale}
\id{MLODY-RPT-0042}
\date{2026-07-24}
\status{Draft}
\requires{MLODY-RFC-0012, MLODY-RFC-0031}
\replaces{MLODY-RPT-0037}
\supersededby{MLODY-RPT-0050}

\begin{document}
\maketitle
\tableofcontents
\section{Findings}
\end{document}
```

All metadata except the title is optional. Empty fields and empty metadata
groups are omitted. `status` accepts only `Draft`, `Active`, `Accepted`,
`Provisional`, `Deferred`, `Rejected`, `Withdrawn`, `Final`, and `Superseded`.

`\mainfile`, `\lastedit`, and `\gitcommit` default to `auto`. The class resolves
the main input file and its modification date with LuaFileSystem. With shell
escape enabled, it also records the current Git commit and appends `(dirty)`
when the worktree has changes. A clean worktree has no marker. Explicit values
override automatic last-edit and Git values; an empty value suppresses the
field. Set `\mainfile{PATH}` when the compiled TeX file is generated from
another source, as in an Org export. Generated TeX should use
`\mainfile{\detokenize{/path/with spaces/source_file.org}}`; the class expands
`\detokenize` before passing the path to Lua.

The class accepts `mode=auto|print|online`; other options are forwarded to
Kaobook.

## Wide tables and other large elements

`mlody-report` provides `mlodyreportwidepages` for content that must use
Kaobook's wide geometry while retaining page breaks:

```tex
\begin{mlodyreportwidepages}
\begin{longtable}{p{0.3\linewidth}p{0.6\linewidth}}
...
\end{longtable}
\end{mlodyreportwidepages}
```

The MLody Org report backend emits this environment when a table opts in with
the `wide` LaTeX attribute. Column widths remain explicit so cell text reflows
predictably:

```org
#+ATTR_LATEX: :wide t :environment longtable :align p{0.3\linewidth}p{0.6\linewidth}
| Key | Description |
|-----+-------------|
| ... | ...         |
```

The layout switch starts and ends on page boundaries. This is deliberate:
Kaobook's `table*` and `widepar` mechanisms work for single-page material, but
cannot safely preserve `longtable` page breaks.

In NEO's Org export dispatcher, use `r p` to build a report PDF or `r o` to
build and open it. Both commands enter the same staged Arara/LuaLaTeX path as
the standard Org PDF action, including the repeated passes required by Minted
and longtable pagination. `r l` emits LaTeX only and does not compile it.

## Smoke test

From the repository root:

```sh
mkdir -p /tmp/mlody-report-smoke /tmp/mlody-report-texmf
TEXINPUTS="$PWD/common/latex/mlody-report//:$PWD/common/latex/mlody//:" \
TEXMFCACHE=/tmp/mlody-report-texmf \
lualatex --shell-escape --halt-on-error --interaction=nonstopmode \
  --output-directory=/tmp/mlody-report-smoke \
  common/latex/mlody-report/tests/standalone.tex

pdftotext /tmp/mlody-report-smoke/standalone.pdf - |
  rg 'Purpose|MLODY-RPT-0042|Draft|Git commit|Last edited'
```

The invalid-status fixture must fail:

```sh
TEXINPUTS="$PWD/common/latex/mlody-report//:$PWD/common/latex/mlody//:" \
TEXMFCACHE=/tmp/mlody-report-texmf \
lualatex --shell-escape --halt-on-error --interaction=nonstopmode \
  --output-directory=/tmp/mlody-report-smoke \
  common/latex/mlody-report/tests/invalid-status.tex
```

The minimal fixture exercises omission of every optional group:

```sh
TEXINPUTS="$PWD/common/latex/mlody-report//:$PWD/common/latex/mlody//:" \
TEXMFCACHE=/tmp/mlody-report-texmf \
lualatex --shell-escape --halt-on-error --interaction=nonstopmode \
  --output-directory=/tmp/mlody-report-smoke \
  common/latex/mlody-report/tests/minimal.tex
```
