# My Homebrew tap

[![CI](https://github.com/FranklinChen/homebrew-tap/actions/workflows/tests.yml/badge.svg)](https://github.com/FranklinChen/homebrew-tap/actions/workflows/tests.yml)

To use my stuff:

```console
$ brew tap FranklinChen/tap
```

## f2c

[f2c](https://www.netlib.org/f2c/) is a Fortran 77 to C converter, originally developed at AT&T Bell Laboratories by S. I. Feldman, David M. Gay, Mark W. Maimone, and N. L. Schryer. It was based on the core of the first complete Fortran 77 compiler, the `f77` program by Feldman and Weinberger.

```console
$ brew install FranklinChen/tap/f2c
```

### History

Because `f77` was itself written in C and used a C compiler back end, f2c inherited excellent portability. After its release as free software through [Netlib](https://www.netlib.org/), f2c became one of the most common ways to compile Fortran code on systems where native Fortran compilers were unavailable or expensive. Several large Fortran libraries, including LAPACK, were made available as C libraries via f2c. The tool also influenced the development of GNU `g77`.

Unlike the other formulae in this tap, f2c is still actively maintained by David M. Gay. The Netlib source receives periodic updates, with the most recent on March 3, 2025.

## Hugs

[Hugs](https://www.haskell.org/hugs/) (Haskell User's Gofer System) is a bytecode interpreter for Haskell 98. It is small, portable, written in C, and provides fast interactive interpretation.

```console
$ brew install --HEAD FranklinChen/tap/hugs
```

### History

Mark P. Jones developed [Gofer](http://web.cecs.pdx.edu/~mpj/pubs.html) at Yale University as a small functional programming language for teaching. On Valentine's Day 1995, he released Hugs, a derivative of Gofer with Haskell compliance. Development continued as a joint effort between the Universities of Nottingham and Yale, with Jones handing off maintainership in January 2000.

The [last official release](https://www.haskell.org/hugs/pages/users_guide/miscellaneous.html) was September 2006, a bugfix to the May 2006 release. Maintenance stopped in 2009. The formula in this tap builds from [a personal fork](https://github.com/FranklinChen/hugs98-plus-Sep2006) that patches the September 2006 source to compile on modern macOS. For serious Haskell work, use [GHC](https://www.haskell.org/ghc/) instead.

## CM3

[CM3](https://github.com/modula3/cm3) (Critical Mass Modula-3) is an open-source compiler and runtime for [Modula-3](https://en.wikipedia.org/wiki/Modula-3), a systems programming language designed for safe, modular software engineering.

```console
$ brew install FranklinChen/tap/cm3
```

**Note:** CM3 is built headless (no X11/GUI packages). For GUI support (Trestle, FormsVBT, etc.) install [XQuartz](https://www.xquartz.org/).

### History

Modula-3 was designed in the late 1980s by Luca Cardelli, Jim Donahue, Mick Jordan, Bill Kalsow, and Greg Nelson at the [Digital Equipment Corporation Systems Research Center](https://en.wikipedia.org/wiki/DEC_Systems_Research_Center) (DEC SRC) and Olivetti Research Center, as a successor to Niklaus Wirth's Modula-2. The language added garbage collection, exception handling, objects, generics, and threads to the Modula lineage while keeping the emphasis on safe, modular interfaces.

DEC SRC produced the first compiler (SRC Modula-3) and a rich set of libraries including the Trestle window toolkit and FormsVBT GUI builder. After DEC was acquired by Compaq and then Hewlett-Packard, the compiler was maintained as "Critical Mass Modula-3" (CM3) by a community that included several of the original DEC SRC engineers. The project went through periods of dormancy but was revived on GitHub, with release d5.12.0 appearing in March 2026, native macOS bootstraps for Apple Silicon and Intel added in May 2026, d5.12.1 released in November 2026, and d5.12.4 released in December 2026.

## GNU Modula-2

[GNU Modula-2](https://gcc.gnu.org/onlinedocs/gm2/) (`gm2`) is the Modula-2 front end of the [GNU Compiler Collection](https://gcc.gnu.org/). It supports the dialects of the second, third and fourth editions of Niklaus Wirth's *Programming in Modula-2* (PIM2, PIM3 and PIM4) and ISO Modula-2, with both the PIM and the ISO libraries.

```console
$ brew install FranklinChen/tap/gcc-m2
```

**Note:** This builds GCC from source, which takes a while. Only `gm2` is linked into Homebrew's `bin`; the rest of this GCC stays private to the formula, so it can be installed alongside Homebrew's own `gcc`.

### History

Niklaus Wirth designed [Modula-2](https://en.wikipedia.org/wiki/Modula-2) as the successor to Pascal; Modula-3 (see [CM3](#cm3)) later built on it. GNU Modula-2 was developed outside GCC for years before [GCC 13](https://gcc.gnu.org/gcc-13/changes.html) added it as a supported language.

Homebrew's own `gcc` formula gained Modula-2 [in July 2024](https://github.com/Homebrew/homebrew-core/pull/177143), but now [builds it only on Linux](https://github.com/Homebrew/homebrew-core/pull/296036), because Homebrew could not reliably relocate the compiler's run-time checking plugin on macOS. The formula in this tap fixes how that plugin is linked.

## Portable CLU

[Portable CLU](https://github.com/OpenCLU/pclu) (`pclu`) compiles [CLU](https://en.wikipedia.org/wiki/CLU_(programming_language)) to C. This also installs `plink`, which links CLU programs, and `cludent`, which indents CLU source.

```console
$ brew install FranklinChen/tap/pclu
```

Compiling and linking are separate steps:

```console
$ pclu -spec hello -opt -compile hello
$ plink -opt -o hello hello.o
```

For the Emacs mode, add `(load-file "/opt/homebrew/opt/pclu/libexec/elisp/setup.el")` to your Emacs configuration.

**Note:** Homebrew's `putty` and `plink1` also install a `plink`, so they cannot be linked at the same time as this. The CLU debugger (`plink -debug`) is not included.

### History

Barbara Liskov and her students at MIT designed CLU in the 1970s. It introduced or popularized abstract data types (its "clusters"), iterators and checked exception handling. Portable CLU is MIT's compiler that generates C; its last MIT release, 3.7, dates from 2016. Valery Ushakov later repaired and modernized it, and [OpenCLU](https://github.com/OpenCLU/pclu) continues from that work. The formula in this tap adds small fixes to build it on macOS.

## Sather

[GNU Sather](https://www.gnu.org/software/sather/) is an object-oriented language similar to Eiffel, designed to be simple, efficient, and safe. It compiles to C as an intermediate step. The compiler requires the [Boehm garbage collector](https://www.hboehm.info/gc/).

```console
$ brew install FranklinChen/tap/sather
```

### History

Sather was originally developed at the [International Computer Science Institute](https://www.icsi.berkeley.edu/) (ICSI) at UC Berkeley. Development there halted at the end of 1998 with the beta version 1.2b, and the project was adopted into [GNU](https://savannah.gnu.org/projects/sather) by Norbert Nemec, with ICSI agreeing to change the license to GPL/LGPL.

Keith Hopper at the University of Waikato (New Zealand) then worked on a 1.3 release, producing seven beta releases (1.3-beta-1 through 1.3-beta-7) between 2000 and 2001. A stable 1.3 was never released. In April 2002, Nemec [declared the project "completely orphaned"](https://lists.gnu.org/archive/html/info-sather/2002-04/msg00026.html) after Hopper could no longer continue due to health constraints and lack of personnel. Nemec characterized it as "hibernation" rather than death, leaving the door open for revival.

A 1.2.3 bugfix release appeared in July 2007. In December 2010 a new package maintainer was [announced on Savannah](https://savannah.gnu.org/projects/sather), but no further development has occurred. The project is effectively dead, and 1.2.3 is the final release.

## Unicon

[Unicon](https://github.com/uniconproject/unicon) (Unified Extended Dialect of Icon) is a very high level, goal-directed, object-oriented programming language descended from [Icon](https://en.wikipedia.org/wiki/Icon_(programming_language)). It extends Icon with objects, packages, networking, concurrency, SNOBOL4-style patterns, and optional 2D/3D graphics.

```console
$ brew install FranklinChen/tap/unicon
```

**Note:** Unicon conflicts with the `icon` formula because both install the `icont` and `iconx` binaries. If you have Icon installed, uninstall it first (`brew uninstall icon`). Unicon is a superset of Icon, so it can run Icon programs.

### History

Ralph Griswold designed Icon at the University of Arizona in the late 1970s as a successor to SNOBOL4, emphasizing goal-directed evaluation and string processing with generators. Clint Jeffery, a student of Griswold, began extending Icon in the 1990s with object orientation, networking, and POSIX interfaces. This work became Unicon, developed at the University of Texas at San Antonio and later the University of Idaho.

Unlike the other formulae in this tap, Unicon is actively maintained, with commits through 2026 and ongoing work including a language server protocol implementation. The formula builds with 2D graphics support via Homebrew's X11 libraries; 3D graphics require [XQuartz](https://www.xquartz.org/).

## Caml Light

[Caml Light](https://github.com/FranklinChen/camllight) is a small, portable bytecode implementation of Caml, a functional language from the ML family. The compiler, linker, librarian, and standard library are written in Caml Light and fully bootstrapped; the runtime and bytecode interpreter are written in standard C, so the whole system is tiny (roughly 100K of runtime plus 100K of bytecode compiler) and easy to port.

```console
$ brew install --HEAD FranklinChen/tap/camllight
```

This is a head-only formula. The wrapper scripts (`camlc`, `camllight`, `camlmktop`) have their standard-library path baked in at build time, so the formula sets `LIBDIR` during the build, not just at install. For modern ML programming, use [OCaml](https://ocaml.org/) instead.

### History

The name Caml stands for Categorical Abstract Machine Language; the original Caml was built at the [Institut National de Recherche en Informatique et en Automatique](https://www.inria.fr/) (INRIA) in France in the mid-1980s. Caml Light, begun around 1990, was a lighter reimplementation centered on a bytecode interpreter written in C, small enough to run on the personal computers of the era. It was designed and produced at INRIA by Xavier Leroy, Damien Doligez, François Rouaix, Jérôme Vouillon, and Pierre Weis, and became a standard teaching language in French higher education through the 1990s.

INRIA's last official release was 0.75, dated January 1999. The research lineage continued elsewhere: Xavier Leroy's Caml Special Light (1995) added a powerful module system, and that work became Objective Caml (OCaml) in 1996, which remains in wide use today. Maintenance of Caml Light itself was later carried on by François Boisson, who took the system from 0.76 through 0.82, with fixes dated 2009 to 2013 addressing 64-bit memory bugs and warnings from modern C compilers. The formula in this tap builds from [a personal fork](https://github.com/FranklinChen/camllight) that patches the 0.82 source to compile and bootstrap on modern macOS.
