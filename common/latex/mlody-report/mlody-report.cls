\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mlody-report}[2026/07/24 Reusable MLody report class]

\RequirePackage{iftex}
\ifLuaTeX\else
  \ClassError{mlody-report}{LuaLaTeX is required}
    {Compile MLody reports with LuaLaTeX.}
\fi

\makeatletter
\def\mlodyreport@mode{auto}
\def\mlodyreport@modekey{mode}

\def\mlodyreport@splitoption#1=#2=#3\@nil{%
  \def\mlodyreport@optionkey{#1}%
  \def\mlodyreport@optionvalue{#2}%
  \ifx\mlodyreport@optionkey\mlodyreport@modekey
    \let\mlodyreport@mode\mlodyreport@optionvalue
  \else
    \PassOptionsToClass{\CurrentOption}{kaobook}%
  \fi
}

\DeclareOption*{%
  \expandafter\mlodyreport@splitoption\CurrentOption==\@nil
}
\ProcessOptions\relax

\def\mlodyreport@auto{auto}
\def\mlodyreport@print{print}
\def\mlodyreport@online{online}
\ifx\mlodyreport@mode\mlodyreport@auto
  \directlua{
    if string.find(tex.jobname, "online") then
      tex.sprint("\\PassOptionsToClass{oneside}{kaobook}")
    else
      tex.sprint("\\PassOptionsToClass{twoside,open=right}{kaobook}")
    end
  }
\else\ifx\mlodyreport@mode\mlodyreport@online
  \PassOptionsToClass{oneside}{kaobook}
\else\ifx\mlodyreport@mode\mlodyreport@print
  \PassOptionsToClass{twoside,open=right}{kaobook}
\else
  \ClassError{mlody-report}{Unknown mode `\mlodyreport@mode'}
    {Use mode=auto, mode=print, or mode=online.}
\fi\fi\fi
\makeatother

\LoadClass{kaobook}

% Render generated list headings, including Contents, at the styled section
% level instead of the book-oriented chapter level.
\setuptoc{toc}{leveldown}

\RequirePackage{mlody-kao-layout}
% Reports have no chapter layer, so number sections directly from 1.
\RedeclareSectionCommand[counterwithout=chapter]{section}
\RequirePackage{mlody-code}
\RequirePackage{mlody-report-wide}
\RequirePackage{mlody-report-metadata}
\RequirePackage{mlody-report-title}

% Keep the standard title API while making every field except the title
% genuinely optional.
\title{}
\subtitle{}
\author{}
\date{}

\endinput
