class Dev3 < Formula
  desc "Terminal-centric project manager for AI coding agents (CLI + headless)"
  homepage "https://h0x91b.github.io/dev-3.0/"
  version "1.70.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://releases.h0x91b.com/dev-3.0/v1.70.0/dev3-cli-macos-arm64.tar.gz"
      sha256 "e9ae3def6e15effbb7bfaa8a4ef696a22d46b1f498fdcc48a150d735074c94e4"
    end
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.70.0/dev3-cli-macos-x64.tar.gz"
      sha256 "6ece2dca93303e91f7d54f48c08f057bf6d83b849bb9f43f081937b225ddf670"
    end
  end

  on_linux do
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.70.0/dev3-cli-linux-x64.tar.gz"
      sha256 "4fe97c1a0c3a74c52a3079192d08cfb4f5a60cb4f05aa7eda283dc914befe8a3"
    end
    on_arm do
      url "https://releases.h0x91b.com/dev-3.0/v1.70.0/dev3-cli-linux-arm64.tar.gz"
      sha256 "fe6b52160e7c8f84732f900a2a47457277c864d59540ccc7f104e46c95213599"
    end
  end

  # No tmux dependency on macOS: the tarball ships a self-contained
  # pinned tmux next to the binary (decisions/2026/07/16/bundle-tmux-macos.md). Linux tarballs
  # don't carry it yet, so Linux keeps the pinned keg — without it a
  # fresh Linux install on a tmux-less box would have no tmux at all.
  on_linux do
    depends_on "h0x91b/dev3/tmux@3.6"
  end
  depends_on "git"
  depends_on "cloudflared"

  def install
    # Everything in the tarball, never a list of names: the app looks for its
    # parts (dist, artifact-template, bifrost, tmux on macOS) next to the real
    # binary, and a part this file does not name would be missing without a word.
    libexec.install Dir["*"]
    # `dev3` is a single binary that is both the CLI and the headless
    # server (`dev3 remote` boots the server in-process). It serves the
    # UI from the sibling `dist/` resolved via realpath(execPath), so it
    # finds itself next to the real binary in libexec.
    bin.install_symlink libexec/"dev3"
  end

  test do
    assert_match "dev3", shell_output("#{bin}/dev3 --version")
  end
end
