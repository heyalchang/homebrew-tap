class Tarmac < Formula
  desc "Launchd agent dashboard, health auditor, and CLI for macOS"
  homepage "https://github.com/heyalchang/tarmac"
  url "https://github.com/heyalchang/tarmac/releases/download/v1.1.0/heyalchang-tarmac-1.1.0.tgz"
  sha256 "92c1fc947695879ff40d79c6904b3980d994a93d8412168860b86abe37030c67"
  license "MIT"

  depends_on "jq"
  depends_on :macos
  depends_on "node@24"

  def install
    node = Formula["node@24"]
    ENV.prepend_path "PATH", node.opt_bin
    system "npm", "install", *std_npm_args
    pkg_dir = libexec/"lib/node_modules/@heyalchang/tarmac"
    bin.install_symlink pkg_dir/"tarmac"
    (bin/"tarmac-server").write <<~SH
      #!/bin/bash
      exec "#{node.opt_bin}/node" "#{pkg_dir}/dist/index.js" "$@"
    SH
    pkgshare.install_symlink pkg_dir/"launchd", pkg_dir/"contrib", pkg_dir/"README.md"
  end

  def caveats
    if (HOMEBREW_PREFIX/"bin/service-hub").exist?
      <<~EOS
        Service Hub detected on this Mac.
        Skip `brew services start tarmac` and ask your agent to register it instead:
          /register-service tarmac #{opt_prefix}

        After `brew upgrade tarmac`, restart the service:
          launchctl kickstart -k "gui/$(id -u)/com.$(whoami).tarmac"

        CLI usage:
          tarmac list
          tarmac audit
      EOS
    else
      <<~EOS
        To run the Tarmac dashboard (http://localhost:9111) as a background service:
          brew services start tarmac

        Optional: if you want managed ports, a health dashboard, and .test domains
        for your local Mac services, you can install Service Hub instead and
        register tarmac with /register-service:
          brew install heyalchang/tap/service-hub

        CLI usage:
          tarmac list
          tarmac audit
      EOS
    end
  end

  service do
    run [opt_bin/"tarmac-server"]
    keep_alive true
    log_path var/"log/tarmac.stdout.log"
    error_log_path var/"log/tarmac.stderr.log"
    environment_variables PATH: "#{formula_opt_bin("node@24")}:#{HOMEBREW_PREFIX}/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  end

  test do
    assert_match "tarmac #{version}", shell_output("#{bin}/tarmac --version")
    assert_match "Usage:", shell_output("#{bin}/tarmac --help")

    port = free_port
    pid = fork do
      ENV["PORT"] = port.to_s
      exec bin/"tarmac-server"
    end
    sleep 2
    assert_match '{"status":"ok"}', shell_output("curl -fsS http://127.0.0.1:#{port}/health")
  ensure
    Process.kill("TERM", pid) if pid
    Process.wait(pid) if pid
  end
end
