class Pclu < Formula
  desc "Portable compiler for the CLU programming language"
  homepage "https://github.com/OpenCLU/pclu"
  url "https://github.com/OpenCLU/pclu/archive/refs/tags/pclu-3.7.3.tar.gz"
  sha256 "82bf02ad17cd1e4fea07f4cb3f54c420ddea134ea8e56e75af44a6148cef6a8c"
  # The MIT notice in COPYRIGHT is closest to SPDX's HPND-Fenneberg-Livingston,
  # but grants rights to "this program" where that template has a fixed "this
  # software", so by the SPDX matching rules it is not that license.
  license :cannot_represent

  # The repository also has tags for snapshots (nbuwe-2024-10-15).
  livecheck do
    url :stable
    regex(/^pclu[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "bdw-gc"

  conflicts_with "plink1", because: "both install a `plink` binary"
  conflicts_with "putty", because: "both install a `plink` binary"

  def install
    # pclu_sys.h defines a function-like macro named `signal`. On macOS
    # <stdlib.h> includes <signal.h>, whose declaration of signal() breaks if
    # the macro is already defined, so include it first.
    inreplace "code/include/pclu_sys.h", "#include <string.h>\n", "#include <stdlib.h>\n#include <string.h>\n"

    # The signal handler asks the garbage collector whether it is running, with
    # a function bdw-gc keeps private. The handler only counts the signal and
    # write()s a message, so it is safe to run during a collection.
    inreplace "code/libasm/Opt/_signal.c", "#define gcflag GC_collection_in_progress()", "#define gcflag 0"

    # plink links the user's programs, so it must find bdw-gc outside this
    # build too. The makefiles need no such change: Homebrew's build
    # environment already has bdw-gc on the search paths.
    inreplace "exe/plink", '-L"${HOME}"/local/lib', "-L#{formula_opt_lib("bdw-gc")}"

    # pclu runs these commands on the C it generates. Clang warns dozens of
    # times about even a small program, and none of it is the user's code.
    inreplace ["cmp/ccdbg.cmd", "cmp/ccopt.cmd"], "-I~CLU/include", "-I~CLU/include -w"

    # The top-level targets depend on each other without saying so.
    ENV.deparallelize
    system "make", "CC=#{ENV.cc}", "CLUHOME=#{buildpath}"

    # The compiler finds its type libraries, C headers and runtime library under
    # CLUHOME, so keep upstream's layout (INSTALL_FILES in the Makefile).
    (libexec/"exe").install "exe/pclu", "exe/plink", "exe/cludent"
    (libexec/"lib").install Dir["lib/*.{lib,spc}"], "lib/short.help"
    (libexec/"cmp").install "cmp/basic.types", Dir["cmp/cc{dbg,opt}.cmd*"]
    (libexec/"code").install "code/include", "code/libpclu_opt.a"
    libexec.install "clu.order"
    libexec.install_symlink "code/include"

    inreplace "elisp/setup.el", "/usr/pclu/elisp", opt_libexec/"elisp"
    libexec.install "elisp"

    %w[pclu plink].each do |program|
      (bin/program).write_env_script libexec/"exe"/program, CLUHOME: opt_libexec
    end
    bin.install_symlink libexec/"exe/cludent"

    man1.install "doc/pclu.1", "doc/plink.1"
    doc.install "COPYRIGHT", "doc/pclu.pdf", "doc/mini-pclu.pdf"
  end

  test do
    # Exercises what distinguishes CLU (a parameterized cluster, an iterator and
    # exception handling) and allocates enough to make the collector run.
    (testpath/"demo.clu").write <<~CLU
      start_up = proc ()
          po: stream := stream$primary_output()
          s: stack[string] := stack[string]$create()
          for i: int in int$from_to(1, 1000000) do
              t: string := int$unparse(i)
              if i // 1000 = 0 then stack[string]$push(s, t) end
              end
          sum: int := 0
          for t: string in stack[string]$elements(s) do
              sum := sum + int$parse(t)
              end
          stream$putl(po, "sum " || int$unparse(sum))
          while true do
              stack[string]$pop(s)
              end
             except when empty: stream$putl(po, "stack empty") end
          end start_up

      stack = cluster [t: type] is create, push, pop, elements
          rep = array[t]
          create = proc () returns (cvt)
              return(rep$new())
              end create
          push = proc (s: cvt, x: t)
              rep$addh(s, x)
              end push
          pop = proc (s: cvt) returns (t) signals (empty)
              return(rep$remh(s))
                 except when bounds: signal empty end
              end pop
          elements = iter (s: cvt) yields (t)
              for x: t in rep$elements(s) do yield(x) end
              end elements
          end stack
    CLU

    system bin/"pclu", "-spec", "demo", "-opt", "-compile", "demo"
    system bin/"plink", "-opt", "-o", "demo", "demo.o"
    assert_equal "sum 500500000\nstack empty\n", shell_output("./demo")

    # cludent reindents CLU source from standard input.
    assert_match(/^\s+end start_up$/, pipe_output(bin/"cludent", (testpath/"demo.clu").read, 0))
  end
end
