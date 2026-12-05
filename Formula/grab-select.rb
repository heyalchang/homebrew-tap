class GrabSelect < Formula
  desc "Read the current text selection from the frontmost macOS app"
  homepage "https://github.com/heyalchang/grab-select"
  url "https://github.com/heyalchang/grab-select/releases/download/v1.0.0/grab-select-1.0.0-macos-universal.tar.gz"
  sha256 "df326eb966302c71201b12dfc0a63fd74d5220bdbf0a4518531487546d2d611e"
  license "MIT"

  depends_on macos: :sonoma

  def install
    bin.install "grab-select"
  end

  def caveats
    <<~EOS
      grab-select requires macOS Accessibility permission to read selections
      or synthesize Cmd+C:
        System Settings -> Privacy & Security -> Accessibility
      Grant access to the terminal or hotkey runner invoking grab-select.
    EOS
  end

  test do
    assert_match "grab-select #{version}", shell_output("#{bin}/grab-select --version")
    assert_match "usage: grab-select", shell_output("#{bin}/grab-select --help")
    assert_match "usage: grab-select", shell_output("#{bin}/grab-select --unknown-flag 2>&1", 2)
  end
end
