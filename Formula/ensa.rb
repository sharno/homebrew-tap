class Ensa < Formula
  desc "Free disk space by deleting what a rebuild or reinstall restores"
  homepage "https://github.com/sharno/ensa"
  version "0.3.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/sharno/ensa/releases/download/v0.3.0/ensa-aarch64-apple-darwin.tar.gz"
      sha256 "a1620d7b1816b8e0091d80e16f2a79890a7336f8aaaa0644ec75a106cc301b48"
    end
    on_intel do
      url "https://github.com/sharno/ensa/releases/download/v0.3.0/ensa-x86_64-apple-darwin.tar.gz"
      sha256 "9ea2f31991870cb045c122f6fcfe940a057df618e766930d27ca9e47ba69eb79"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/ensa/releases/download/v0.3.0/ensa-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e87dd1e29abdac02c30efb55e943ded4c39491a30614a6a35604b70761e8d802"
    end
    on_intel do
      url "https://github.com/sharno/ensa/releases/download/v0.3.0/ensa-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "172d578d85dbc769399eb5cac1610c7bbd11dd3f94ffd3befad9e187753720a5"
    end
  end

  def install
    bin.install "ensa"
  end

  def caveats
    <<~EOS
      See what ensa would delete with . To run it daily:
        ensa schedule install
      To seed new git worktrees with their siblings' build output:
        ensa hook install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ensa --version")
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    assert_match "cargo-targets", shell_output("#{bin}/ensa list")
  end
end
