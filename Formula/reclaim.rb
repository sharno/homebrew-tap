class Reclaim < Formula
  desc "Free disk space by deleting what a rebuild or reinstall restores"
  homepage "https://github.com/sharno/reclaim"
  version "0.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/sharno/reclaim/releases/download/v0.2.0/reclaim-aarch64-apple-darwin.tar.gz"
      sha256 "34ce795050ba2ada68dae00cea6c04b098a1e8aa32c33a8e59d42359ae537c5c"
    end
    on_intel do
      url "https://github.com/sharno/reclaim/releases/download/v0.2.0/reclaim-x86_64-apple-darwin.tar.gz"
      sha256 "85529b8759f33487f13061c9d8608c415e09fe4902b0adaab5e390dc8d50465c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/sharno/reclaim/releases/download/v0.2.0/reclaim-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "53429a45de0b9672d95cc2c5ceabccca2be6a8ae613f97c693f7027df84075e1"
    end
    on_intel do
      url "https://github.com/sharno/reclaim/releases/download/v0.2.0/reclaim-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "9bcbcdfc0e9d6b77e7ab313d61a4bc252ddf7ae860a1f06a7a2088a3f8b4a4b1"
    end
  end

  def install
    bin.install "reclaim"
  end

  def caveats
    <<~EOS
      See what reclaim would delete with . To run it daily:
        reclaim schedule install
      To seed new git worktrees with their siblings' build output:
        reclaim hook install
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/reclaim --version")
    ENV["XDG_CONFIG_HOME"] = testpath/"config"
    assert_match "cargo-targets", shell_output("#{bin}/reclaim list")
  end
end
