\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mlody-book}[2026/07/24 Reusable MLody book class]

\RequirePackage{iftex}
\ifLuaTeX\else
  \ClassError{mlody-book}{LuaLaTeX is required}
    {Compile MLody books with LuaLaTeX.}
\fi

\makeatletter
\edef\mlodybook@classpath{\@currpath}
\def\mlodybook@mode{auto}
\def\mlodybook@chapterbanners{auto}
\def\mlodybook@chapterbibliographies{manual}
\def\mlodybook@assetrootoption{auto}
\def\mlodybook@modekey{mode}
\def\mlodybook@chapterbannerskey{chapter-banners}
\def\mlodybook@chapterbibliographieskey{chapter-bibliographies}
\def\mlodybook@assetrootkey{asset-root}

\def\mlodybook@splitoption#1=#2=#3\@nil{%
  \def\mlodybook@optionkey{#1}%
  \def\mlodybook@optionvalue{#2}%
  \ifx\mlodybook@optionkey\mlodybook@modekey
    \let\mlodybook@mode\mlodybook@optionvalue
  \else\ifx\mlodybook@optionkey\mlodybook@chapterbannerskey
    \let\mlodybook@chapterbanners\mlodybook@optionvalue
  \else\ifx\mlodybook@optionkey\mlodybook@chapterbibliographieskey
    \let\mlodybook@chapterbibliographies\mlodybook@optionvalue
  \else\ifx\mlodybook@optionkey\mlodybook@assetrootkey
    \let\mlodybook@assetrootoption\mlodybook@optionvalue
  \else
    \PassOptionsToClass{\CurrentOption}{kaobook}%
  \fi\fi\fi\fi
}

\DeclareOption*{%
  \expandafter\mlodybook@splitoption\CurrentOption==\@nil
}
\ProcessOptions\relax

\def\mlodybook@auto{auto}
\def\mlodybook@print{print}
\def\mlodybook@online{online}
% The resolved mode outlives the kaobook option handoff: artwork selection
% (low-resolution online, full-resolution print) keys off this switch.
\newif\ifmlodybookonline
\ifx\mlodybook@mode\mlodybook@auto
  \directlua{
    if string.find(tex.jobname, "online") then
      tex.sprint("\\mlodybookonlinetrue")
      tex.sprint("\\PassOptionsToClass{oneside}{kaobook}")
    else
      tex.sprint("\\mlodybookonlinefalse")
      tex.sprint("\\PassOptionsToClass{twoside,open=right}{kaobook}")
    end
  }
\else\ifx\mlodybook@mode\mlodybook@online
  \mlodybookonlinetrue
  \PassOptionsToClass{oneside}{kaobook}
\else\ifx\mlodybook@mode\mlodybook@print
  \mlodybookonlinefalse
  \PassOptionsToClass{twoside,open=right}{kaobook}
\else
  \ClassError{mlody-book}{Unknown mode `\mlodybook@mode'}
    {Use mode=auto, mode=print, or mode=online.}
\fi\fi\fi

\LoadClass{kaobook}

\newif\ifmlodybookchapterbanners
\def\mlodybook@true{true}
\def\mlodybook@false{false}
\ifx\mlodybook@chapterbanners\mlodybook@auto
  \directlua{
    if os.getenv("MLODY_DRAFT") == "1" then
      tex.sprint("\\mlodybookchapterbannersfalse")
    else
      tex.sprint("\\mlodybookchapterbannerstrue")
    end
  }
\else\ifx\mlodybook@chapterbanners\mlodybook@true
  \mlodybookchapterbannerstrue
\else\ifx\mlodybook@chapterbanners\mlodybook@false
  \mlodybookchapterbannersfalse
\else
  \ClassError{mlody-book}
    {Unknown chapter-banners value `\mlodybook@chapterbanners'}
    {Use chapter-banners=auto, chapter-banners=true, or chapter-banners=false.}
\fi\fi\fi

\ifx\mlodybook@assetrootoption\mlodybook@auto
  \edef\mlodybook@assetroot{\mlodybook@classpath assets/images/}
\else
  \edef\mlodybook@assetroot{\mlodybook@assetrootoption/}
\fi
\newcommand{\mlodybookasset}[1]{\mlodybook@assetroot#1}
% Artwork ships in two resolutions. The variant token sits immediately after
% the family name, so it works as a suffix (titlepage-mlody-lores.png) and as
% an infix (chapter-title-lores-7.png) alike.
\newcommand{\mlodybookassetvariant}{}
\ifmlodybookonline
  \renewcommand{\mlodybookassetvariant}{-lores}
\fi
\makeatother

\RequirePackage{imakeidx}
\RequirePackage[english]{babel}
\RequirePackage[english=british]{csquotes}
\RequirePackage{kaobiblio}
\RequirePackage{kaotheorems}
\RequirePackage{kaorefs}
\makeatletter
\def\mlodybook@manual{manual}
\def\mlodybook@automatic{automatic}
\ifx\mlodybook@chapterbibliographies\mlodybook@automatic
  \RequirePackage{mlody-book-bibliography}
\else\ifx\mlodybook@chapterbibliographies\mlodybook@manual
\else
  \ClassError{mlody-book}
    {Unknown chapter-bibliographies value `\mlodybook@chapterbibliographies'}
    {Use chapter-bibliographies=manual or chapter-bibliographies=automatic.}
\fi\fi
\makeatother
\RequirePackage{subcaption}
\RequirePackage{framed}
\RequirePackage{float}
\RequirePackage{etoolbox}
\RequirePackage{mlody-book-targets}
\RequirePackage{mlody-book-layout}
\RequirePackage{mlody-code}
\makeindex[title=Index, intoc]

\newcommand{\mlodybooktagline}{Compose\taglineseparator Harmonize\taglineseparator Execute}
\newcommand{\mlodybooktitlebanner}{titlepage-mlody\mlodybookassetvariant.png}
\newcommand{\mlodybooksignature}{auto}

\pgfkeys{
  /mlodybook/.is family,
  /mlodybook,
  tagline/.store in=\mlodybooktagline,
  title-banner/.store in=\mlodybooktitlebanner,
  signature/.store in=\mlodybooksignature,
}
\newcommand{\mlodybooksetup}[1]{\pgfkeys{/mlodybook,#1}}

\makeatletter
\newcommand{\mlodybook@renderauthor}{%
  \ifdefstring{\mlodybooksignature}{none}{%
    {\fontsize{16}{20}\selectfont\sffamily\bfseries\@author}%
  }{%
    \ifdefstring{\mlodybooksignature}{auto}{%
      \ifdefstring{\@author}{Maurizio Vitale}{%
      \includegraphics[width=4cm]{\mlodybookasset{signature.png}}%
      }{%
        {\fontsize{16}{20}\selectfont\sffamily\bfseries\@author}%
      }%
    }{%
      \includegraphics[width=4cm]{\mlodybookasset{\mlodybooksignature}}%
    }%
  }%
}

\newcommand{\makemlodytitle}{%
  \definecolor{titlecolor}{HTML}{322E32}%
  \begin{titlepage}
    \thispagestyle{empty}%
    \null
    \begin{tikzpicture}[remember picture, overlay]
      \node[anchor=north, inner sep=0pt] (banner)
        at (current page.north) {%
          \includegraphics[width=\paperwidth]
            {\mlodybookasset{\mlodybooktitlebanner}}%
        };
      \node[
        anchor=center,
        text=titlecolor,
        font=\fontsize{40}{48}\selectfont\bfseries\sffamily
      ] at (banner.center) {\@title};
      \node[
        anchor=north,
        yshift=-2cm,
        text=titlecolor!80,
        font=\fontsize{18}{22}\sffamily\itshape
      ] at (banner.south) {\mlodybooktagline};
      \node[
        anchor=south east,
        xshift=-2cm,
        yshift=1cm
      ] at (current page.south east) {\mlodybook@renderauthor};
    \end{tikzpicture}
  \end{titlepage}
}
\makeatother

\endinput
