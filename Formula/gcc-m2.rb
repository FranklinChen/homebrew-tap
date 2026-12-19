class GccM2 < Formula
  desc "GNU Modula-2 compiler (GCC front end)"
  homepage "https://gcc.gnu.org/onlinedocs/gm2/"
  url "https://ftpmirror.gnu.org/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz"
  mirror "https://ftp.gnu.org/gnu/gcc/gcc-16.2.0/gcc-16.2.0.tar.xz"
  sha256 "e6738e29597f733270731aa90600f37ffdc045079dfc27ec7e8192cc81085c3e"
  license "GPL-3.0-or-later" => { with: "GCC-exception-3.1" }

  livecheck do
    url "https://ftpmirror.gnu.org/gcc/"
    regex(%r{href=["']?gcc[._-]v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  # macOS make is too old: it has intermittent parallel build failures.
  depends_on "make" => :build
  depends_on "gmp"
  depends_on "isl"
  depends_on "libmpc"
  # Homebrew core's gcc builds Modula-2 on Linux; only macOS lacks it.
  depends_on :macos
  depends_on "mpfr"
  depends_on "zstd"

  uses_from_macos "flex" => :build
  uses_from_macos "m4" => :build

  # The Darwin maintainer's branch (https://github.com/iains/gcc-16-branch),
  # which Apple Silicon needs, as the diff Homebrew core's gcc applies. Pinned
  # to a homebrew-core commit, so core's later edits cannot change it.
  patch do
    url "https://raw.githubusercontent.com/Homebrew/homebrew-core/4a334d2f90f786c3fc86cbc9cf72b2f13961b078/Patches/gcc/gcc-16.2.0.diff"
    sha256 "578a78ae0bc62a02f260b6a20c7f23e71deee16ed644e9cb5619247be4df5a71"
  end

  def install
    # GCC will suffer build errors if forced to use a particular linker.
    ENV.delete "LD"

    # The Modula-2 makefile links its run-time checking plugin, m2rte, with
    # flags of its own, so the header padding in make_args below never reaches
    # it. Homebrew then cannot replace the plugin's short install name with its
    # full path, and reports the install as failed. That failure is why core
    # dropped Modula-2 on macOS: https://github.com/Homebrew/homebrew-core/pull/221029
    inreplace "gcc/m2/Make-lang.in",
              "PLUGINLDFLAGS += -nodefaultlibs",
              "PLUGINLDFLAGS += -nodefaultlibs -Wl,-headerpad_max_install_names"

    # Everything installs into libexec and only gm2 is linked, so this formula
    # coexists with core's gcc, whose programs have the same names. The prefix
    # is the opt path, so that GCC records no versioned Cellar path; DESTDIR
    # redirects the installation, which is then moved into the keg.
    #
    # C and C++ are not optional: GCC is written in C++ and always builds C.
    args = %W[
      --prefix=#{opt_libexec}
      --disable-nls
      --enable-checking=release
      --with-gcc-major-version-only
      --enable-languages=c,c++,m2
      --with-gmp=#{formula_opt_prefix("gmp")}
      --with-mpfr=#{formula_opt_prefix("mpfr")}
      --with-mpc=#{formula_opt_prefix("libmpc")}
      --with-isl=#{formula_opt_prefix("isl")}
      --with-zstd=#{formula_opt_prefix("zstd")}
      --with-pkgversion=#{tap.name}\ #{name}\ #{pkg_version}
      --with-bugurl=#{tap.issues_url}
      --with-system-zlib
    ]
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    args << "--build=#{cpu}-apple-darwin#{OS.kernel_version.major}"
    # macOS has no /usr/include, so gm2 must know where the SDK is.
    args << "--with-sysroot=#{MacOS.sdk_path}"

    # Leave room in every Mach-O header for Homebrew's longer install names.
    make_args = %w[
      BOOT_LDFLAGS=-Wl,-headerpad_max_install_names
      LDFLAGS_FOR_TARGET=-Wl,-headerpad_max_install_names
    ]

    mkdir "build" do
      system "../configure", *args
      system "gmake", *make_args
      # Not install-strip: stripped binaries cannot load plugins on macOS.
      system "gmake", "install", "DESTDIR=#{buildpath}/instdir"
    end
    libexec.install (buildpath/"instdir#{opt_libexec}").children

    bin.install_symlink libexec/"bin/gm2"
    man1.install_symlink libexec/"share/man/man1/gm2.1"
  end

  test do
    (testpath/"hello.mod").write <<~MODULA2
      MODULE hello;
      FROM InOut IMPORT WriteString, WriteLn;
      BEGIN
        WriteString("Hello, world!");
        WriteLn;
      END hello.
    MODULA2
    system bin/"gm2", "-o", "hello", "hello.mod"
    assert_equal "Hello, world!\n", shell_output("./hello")

    # The m2rte plugin reports run-time errors at compile time, such as this
    # assignment beyond the subrange. Expecting its diagnostic proves that the
    # plugin loaded, which a program that merely compiles would not.
    (testpath/"range.mod").write <<~MODULA2
      MODULE range;
      VAR
        small: [1..10];
        i: INTEGER;
      BEGIN
        i := 11;
        small := i;
      END range.
    MODULA2
    output = shell_output("#{bin}/gm2 -O2 -fsoft-check-all -fm2-plugin -c range.mod 2>&1", 1)
    assert_match "runtime error will occur", output
  end
end
