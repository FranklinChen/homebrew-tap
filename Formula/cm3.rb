class Cm3 < Formula
  desc "Critical Mass Modula-3 compiler and runtime"
  homepage "https://github.com/modula3/cm3"
  url "https://github.com/modula3/cm3/archive/refs/tags/d5.12.4.tar.gz"
  sha256 "4ff947888b3022865a636a1817af6939db78e2fc32a1e83a6574bed5527477eb"
  license :cannot_represent

  livecheck do
    url :stable
    regex(/^d?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  # The m3odbc package links against iODBC, which macOS SDKs no longer ship.
  depends_on "libiodbc"

  # Transpiled C++ sources of a native Darwin compiler: each asset's
  # CMakeLists.txt sets its own M3Target (ARM64_DARWIN or AMD64_DARWIN).
  #
  # Source and bootstrap are both d5.12.4. Upstream's
  # .github/workflows/make-release.yml at this tag pairs the d5.12.3
  # Darwin bootstrap with the d5.12.4 source, and the release notes say
  # the d5.12.3 bootstraps build d5.12.4. The release nevertheless
  # publishes d5.12.4 bootstraps built from this tag, upstream's verify
  # job installs each distribution from its own bootstrap before
  # publishing, and this formula uses the matching pair, as it did for
  # d5.12.1.
  resource "bootstrap" do
    on_arm do
      url "https://github.com/modula3/cm3/releases/download/d5.12.4/cm3-boot-ARM64_DARWIN-d5.12.4.tar.xz"
      sha256 "3eff385da765fa31084ccc655c4e240f0676670db38a87e5206a22b0aefe45bd"
    end
    on_intel do
      url "https://github.com/modula3/cm3/releases/download/d5.12.4/cm3-boot-AMD64_DARWIN-d5.12.4.tar.xz"
      sha256 "502959e894b8e2050bd406d003f1a6ebc3ac4c2716f6eada3dc765596545c110"
    end
  end

  def install
    bootstrap_dir = buildpath/"bootstrap"
    resource("bootstrap").stage(bootstrap_dir)

    # Stage 1: build bootstrap cm3 + mklib from transpiled C++ sources.
    #
    # Everything installs into libexec, not the prefix: cm3 finds its
    # configuration beside its own executable (bin/cm3.cfg sets INSTALL_ROOT
    # to bin/.., then reads bin/config/<TARGET>, pkg/ and lib/), and Homebrew
    # allows only executables in bin. The executables are wrapped below.
    boot_build = buildpath/"boot-build"
    system "cmake", "-S", bootstrap_dir, "-B", boot_build,
           "-G", "Ninja",
           "-DCMAKE_INSTALL_PREFIX=#{libexec}"
    system "cmake", "--build", boot_build
    system "cmake", "--install", boot_build

    # Darwin.common's configure_odbc probes /opt/homebrew/lib, /usr/local/lib
    # and /opt/local/lib for libiodbc.dylib. Homebrew's libiodbc is keg-only
    # (it conflicts with unixodbc), so none of those paths contains it. Append
    # the override at the end of the target's config; stage 2 installs that
    # config into libexec/bin/config, so the installed compiler links ODBC
    # programs.
    (buildpath/"m3-sys/cminstall/src/config"/m3_target).append_lines <<~QUAKE

      % Homebrew override: keg-only libiodbc.
      SYSTEM_LIBS{"ODBC"} = ["-L#{formula_opt_lib("libiodbc")}", "-liodbc", "-liodbcinst"]
    QUAKE

    # concierge overwrites the installed compiler between self-build passes.
    # macOS caches signatures by file identity, so overwriting an executable
    # can SIGKILL the next launch even when its signature is valid on disk.
    # Copy to a fresh file and atomically replace it before running it again.
    # https://developer.apple.com/documentation/security/updating-mac-software
    inreplace "scripts/concierge.py",
              "                self.cp(item, dst)\n            else:",
              [
                "                self.cp(item, dst / (exe + \".new\"))",
                "                if not self.no_action():",
                "                    os.replace(dst / (exe + \".new\"), dst / exe)",
                "            else:",
              ].join("\n")

    # Stage 2: full upgrade from Modula-3 sources (headless, no X11/GUI)
    ENV.prepend_path "PATH", libexec/"bin"
    ENV["CM3_INSTALL"] = libexec.to_s
    system "python3", "scripts/concierge.py", "full-upgrade", "--backend", "c", "headless"

    # Re-sign Mach-O binaries: the build modifies them after linking,
    # invalidating ad-hoc code signatures (same pattern as unicon.rb).
    # safe_popen_read runs `file` without a shell and fails loudly.
    mach_o = Dir[libexec/"{bin,lib}/**/*"].select do |f|
      File.file?(f) && !File.symlink?(f) &&
        Utils.safe_popen_read("file", "-b", f).include?("Mach-O")
    end
    system "codesign", "-fs", "-", *mach_o

    # Wrap every executable in libexec/bin. A wrapper execs the binary by its
    # path, so cm3 finds cm3.cfg beside it; a symlink would leave it looking
    # in Homebrew's bin. The path is the version-independent opt one: cm3
    # bakes INSTALL_ROOT into the rpaths and -L flags of programs it builds,
    # and a Cellar path would break those programs on the next upgrade.
    programs = (libexec/"bin").children.select { |f| f.file? && f.executable? }
    bin.write_exec_script programs.map { |f| opt_libexec/"bin"/f.basename }
    man.install Dir[libexec/"man/*"]
  end

  # The cm3 target name for this Mac; it also names the build output
  # directory, which the test needs.
  def m3_target
    Hardware::CPU.arm? ? "ARM64_DARWIN" : "AMD64_DARWIN"
  end

  def caveats
    <<~EOS
      CM3 is built headless (no X11/GUI packages).
      For GUI support (Trestle, FormsVBT, etc.) you need XQuartz:
        brew install --cask xquartz
    EOS
  end

  test do
    # Create a minimal Modula-3 package
    (testpath/"src").mkpath
    (testpath/"src"/"m3makefile").write <<~M3MAKEFILE
      import("libm3")
      implementation("Hello")
      program("hello")
    M3MAKEFILE
    (testpath/"src"/"Hello.m3").write <<~M3
      MODULE Hello EXPORTS Main;
      IMPORT IO;
      BEGIN
        IO.Put("Hello from CM3!\\n");
      END Hello.
    M3

    system bin/"cm3", "-build"

    # Output lands in a target-specific subdirectory
    assert_equal "Hello from CM3!\n", shell_output("#{testpath}/#{m3_target}/hello")
  end
end
