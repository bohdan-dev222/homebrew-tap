class RarOpener < Formula
  desc "Open .rar files like .zip: double-click and get a folder"
  homepage "https://github.com/bohdan-dev222/rar-opener"
  url "https://github.com/bohdan-dev222/rar-opener/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "9ac9c992f66407aee10149c786a83b9f9ef4084404025a8c3e87d0835995cd88"
  license all_of: ["MIT", :cannot_represent]
  revision 1

  bottle do
    root_url "https://github.com/bohdan-dev222/homebrew-tap/releases/download/rar-opener-1.0.0_1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a6908f4a4d511f84430f96aba78676b972e6067474c61a850d425c9671bfa925"
    sha256 cellar: :any_skip_relocation, sequoia:       "d0ed30f1ac09303a71a85fa29257b075259bd4ce0b97ba437a29ba9e11b4fa5f"
  end

  depends_on macos: :monterey

  def install
    system "make", "VERSION=#{version}"
    prefix.install "build/RarOpener.app"
    (bin/"rar-opener").write <<~SH
      #!/bin/sh
      app="#{var}/rar-opener/RarOpener.app"
      [ -d "$app" ] || app="#{opt_prefix}/RarOpener.app"
      exec "$app/Contents/MacOS/RarOpener" "$@"
    SH
  end

  # macOS remembers apps by their real path, and the one in the Cellar changes
  # with every version. This copy stays in place, so upgrades need no new setup.
  post_install_steps do
    remove "rar-opener/RarOpener.app", base: :var, recursive: true
    mkdir_p "rar-opener", base: :var
    copy "RarOpener.app", "rar-opener/RarOpener.app", target_base: :var, recursive: true
  end

  def caveats
    <<~EOS
      To open .rar files with a double-click, run this once:
        rar-opener register
      If another app still opens them, run:
        open "#{var}/rar-opener/RarOpener.app"
    EOS
  end

  test do
    (testpath/"bad.rar").write "not an archive"
    assert_match "RAR", shell_output("#{bin}/rar-opener extract bad.rar 2>&1", 1)
  end
end
