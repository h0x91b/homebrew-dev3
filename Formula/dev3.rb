class Dev3 < Formula
  desc "Terminal-centric project manager for AI coding agents (CLI + headless)"
  homepage "https://h0x91b.github.io/dev-3.0/"
  version "1.69.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://releases.h0x91b.com/dev-3.0/v1.69.0/dev3-cli-macos-arm64.tar.gz"
      sha256 "dfa14aeb516b13ba9f0a47bf34358a767728bd95b59e3a2708f8470639a5e3cf"
    end
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.69.0/dev3-cli-macos-x64.tar.gz"
      sha256 "13894273ed47ccc297332081c5250cf57f02a523010f0fbc200612afbff69bb8"
    end
  end

  on_linux do
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.69.0/dev3-cli-linux-x64.tar.gz"
      sha256 "193635046087ca2bfd105c7193f94c46ab7218f8640723c4a05aba56a0c08030"
    end
    on_arm do
        url "https://releases.h0x91b.com/dev-3.0/v1.69.0/dev3-cli-linux-arm64.tar.gz"
        sha256 "493df5758d6d68df9ec81143691c6e15f568a6476b274b14cc2ed0c7571c8f08"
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
    # artifact-template ships in every CLI tarball (create-cli-tarball.sh)
    # and MUST land next to the binary in libexec — the app resolves it at
    # libexec/artifact-template. Without it, launching ANY task fails with
    # "Bundled dev3 artifact template not found".
    libexec.install "dev3", "dist", "artifact-template"
    chmod 0755, libexec/"dev3"
    # Bundled self-contained tmux (macOS tarballs only). The app
    # resolves it at libexec/tmux/tmux — next to the real binary,
    # same layout as the extracted tarball.
    if File.exist?("tmux")
      libexec.install "tmux"
      chmod 0755, libexec/"tmux/tmux"
    end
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
