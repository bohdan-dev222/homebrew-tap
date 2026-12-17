class RarOpener < Formula
  desc "Open .rar files like .zip: double-click and get a folder"
  homepage "https://github.com/bohdan-dev222/rar-opener"
  url "https://github.com/bohdan-dev222/rar-opener/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "9ac9c992f66407aee10149c786a83b9f9ef4084404025a8c3e87d0835995cd88"
  license all_of: ["MIT", :cannot_represent]
  revision 1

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
