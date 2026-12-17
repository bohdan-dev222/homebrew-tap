class RarOpener < Formula
  desc "Open .rar files like .zip: double-click and get a folder"
  homepage "https://github.com/bohdan-dev222/rar-opener"
  url "https://github.com/bohdan-dev222/rar-opener/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "9ac9c992f66407aee10149c786a83b9f9ef4084404025a8c3e87d0835995cd88"
  license all_of: ["MIT", :cannot_represent]

  bottle do
    root_url "https://github.com/bohdan-dev222/homebrew-tap/releases/download/rar-opener-1.0.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f2b959d7e3532b13c0b62d17e0287947b8e7988b99c69d14b28ed8d5d9f251e6"
    sha256 cellar: :any_skip_relocation, sequoia:       "6684fbc9e4dd4d702e35aafb5da44bed4ccf6605b605af6db4a09197c19482ec"
  end

  depends_on macos: :monterey

  def install
    system "make", "VERSION=#{version}"
    prefix.install "build/RarOpener.app"
    bin.write_exec_script prefix/"RarOpener.app/Contents/MacOS/RarOpener"
    mv bin/"RarOpener", bin/"rar-opener"
  end

  post_install_steps do
    run "rar-opener", args: ["register"], base: :bin
  end

  def caveats
    <<~EOS
      Double-click any .rar file in Finder to unpack it.
      If another app opens it, run:
        open "#{opt_prefix}/RarOpener.app"
    EOS
  end

  test do
    (testpath/"bad.rar").write "not an archive"
    assert_match "RAR", shell_output("#{bin}/rar-opener extract bad.rar 2>&1", 1)
  end
end
