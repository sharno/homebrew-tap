class Ensa < Formula
  desc "Free disk space for AI coding agents and their git worktrees"
  homepage "https://github.com/sharno/ensa"
  version "0.4.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/sharno/ensa/releases/download/v0.4.0/ensa-aarch64-apple-darwin.tar.gz"
      sha256 "785ad32df2f3fd33816bd52b767c83120c391df71ce2ae97012cf5b3276de502"
    end
    on_intel do
      url "https://github.com/sharno/ensa/releases/download/v0.4.0/ensa-x86_64-apple-darwin.tar.gz"
      sha256 "05167e60d173b0b89a4c9402bdcf086eff4bdd042897bb6ba044240d2d26a072"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/ensa/releases/download/v0.4.0/ensa-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "f6ec1590a66ca1dd74d6c102c8d254f9760b6edd3e92007dafcf35fbf9a9e18a"
    end
    on_intel do
      url "https://github.com/sharno/ensa/releases/download/v0.4.0/ensa-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "128e5f3b975d3428244e6255bde707554415faa5a30382dd0e9bdb8747855f29"
    end
  end

  def install
    bin.install "ensa"
  end

  def caveats
    <<~EOS
      See what ensa would delete with `ensa plan`. To run it daily:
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
