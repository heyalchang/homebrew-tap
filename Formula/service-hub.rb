class ServiceHub < Formula
  desc "Local service registry and health dashboard for always-on Mac apps"
  homepage "https://github.com/heyalchang/service-hub"
  url "https://github.com/heyalchang/service-hub/releases/download/v1.4.0/heyalchang-service-hub-1.4.0.tgz"
  sha256 "aeea79406b0df0e72e1a6620cf80833bd21d50fc37f20bcb566fc3fc9c68823a"
  license "MIT"

  depends_on :macos
  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    pkg_dir = libexec/"lib/node_modules/@heyalchang/service-hub"
    pkgshare.install_symlink pkg_dir/"skills", pkg_dir/"examples", pkg_dir/"README.md"
  end

  def caveats
    <<~EOS
      To start the Service Hub dashboard (http://127.0.0.1:9100):
        service-hub service install

      To give Claude Code or Codex the bundled skills (register-service, setup-caddy):
        mkdir -p ~/.claude/skills   # or ~/.codex/skills
        ln -sfn "#{opt_pkgshare}/skills/"* ~/.claude/skills/

      Or ask your coding agent to finish setup using:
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
