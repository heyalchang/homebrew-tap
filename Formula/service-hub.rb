class ServiceHub < Formula
  desc "Local service registry and health dashboard for always-on Mac apps"
  homepage "https://github.com/heyalchang/service-hub"
  url "https://github.com/heyalchang/service-hub/releases/download/v1.4.2/heyalchang-service-hub-1.4.2.tgz"
  sha256 "a794fa57e030547dae40830d9e1f01c8b3ced1a4e07648594c3384146aa4eb6b"
  license "MIT"

  bottle do
    root_url "https://github.com/heyalchang/service-hub/releases/download/v1.4.2"
    rebuild 1
    sha256 cellar: :any_skip_relocation, all: "780536d2479124983e8ddb91ba4bcc7ffdd51adf487df8d0db37823d6bc243d5"
  end

  depends_on :macos
  depends_on "node@24"

  def install
    node = Formula["node@24"]
    ENV.prepend_path "PATH", node.opt_bin
    system "npm", "install", *std_npm_args
    pkg_dir = libexec/"lib/node_modules/@heyalchang/service-hub"
    (bin/"service-hub").write <<~SH
      #!/bin/bash
      exec "#{node.opt_bin}/node" "#{pkg_dir}/dist/cli.js" "$@"
    SH
    pkgshare.install_symlink pkg_dir/"skills", pkg_dir/"examples", pkg_dir/"README.md"
  end

  def caveats
    <<~EOS
      To start the Service Hub dashboard (http://127.0.0.1:9100) and link the
      bundled skills (register-service, setup-caddy) into ~/.claude/skills and
      ~/.codex/skills:
        service-hub service install

      Optional: for local .test domains (including http://hub.test), run in Claude Code or Codex:
        /setup-caddy

      After `brew upgrade service-hub`, restart the hub:
        launchctl kickstart -k "gui/$(id -u)/io.github.heyalchang.service-hub"

      Docs:
        #{opt_pkgshare}/README.md
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/service-hub --version")
    assert_match "Usage:", shell_output("#{bin}/service-hub --help")
    assert_path_exists pkgshare/"skills/register-service/SKILL.md"
    assert_path_exists pkgshare/"skills/setup-caddy/SKILL.md"
  end
end
