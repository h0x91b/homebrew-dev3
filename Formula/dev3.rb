class Dev3 < Formula
  desc "Terminal-centric project manager for AI coding agents (CLI + headless)"
  homepage "https://h0x91b.github.io/dev-3.0/"
  version "1.66.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://releases.h0x91b.com/dev-3.0/v1.66.1/dev3-cli-macos-arm64.tar.gz"
      sha256 "ee5cd8e8b7cec79e2fbd8507b5548ef3b3a48e7fff15815cfb57a71ee94af712"
    end
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.66.1/dev3-cli-macos-x64.tar.gz"
      sha256 "50a9627f0e0675121143aa0ea70bda3844b46a3f7e92e5dcdc51cbda0b60681b"
    end
  end

  on_linux do
    on_intel do
      url "https://releases.h0x91b.com/dev-3.0/v1.66.1/dev3-cli-linux-x64.tar.gz"
      sha256 "758646c2431bf52ff5f1faab478bf7a6df43e3df91467f0ba7a97be07f9c872a"
    end
    on_arm do
        url "https://releases.h0x91b.com/dev-3.0/v1.66.1/dev3-cli-linux-arm64.tar.gz"
        sha256 "e8ea0d358c17ff5aa0c0dcb6a75e3f45052214fc3adca2c9e38b49b746ba5802"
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
