class Obi < Formula
  desc "Tiling window manager and status bar for macOS, no SIP changes"
  homepage "https://github.com/hmepas/obi"
  url "https://github.com/hmepas/obi/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "f8979ade58e64c94254e78fc9a70070642222021314c0a879d5af21f30b3977c"

  head "https://github.com/hmepas/obi.git", branch: "main"

  depends_on xcode: ["15.0", :build]
  depends_on macos: :sonoma

  def install
    system "swift", "build", "--disable-sandbox", "-c", "release"
    # Location access (needed for the Wi-Fi name) is only granted to app bundles started by
    # their real path, so bin/obi is an exec script rather than a symlink.
    # Homebrew points HOME at a temp dir during the build, which hides the login keychain;
    # bundle.sh needs it to find the "obi Code Signing" identity (TCC grants follow it).
    with_env(HOME: Etc.getpwuid.dir) do
      system "scripts/bundle.sh", ".build/release/obi", prefix/"obi.app"
    end
    bin.write_exec_script prefix/"obi.app/Contents/MacOS/obi"
  end

  service do
    run [opt_prefix/"obi.app/Contents/MacOS/obi"]
    keep_alive true
    process_type :interactive
    log_path var/"log/obi.log"
    error_log_path var/"log/obi.log"
  end

  def caveats
    <<~EOS
      obi is a yabai-inspired tiling window manager and status bar in one process.
      It needs no scripting addition, so SIP can stay enabled.

      Before starting:
        System Settings → Privacy & Security → Accessibility: allow obi.app
        System Settings → Desktop & Dock → "Displays have separate Spaces": on
        System Settings → Control Center → Automatically hide and show the menu bar
      Config: ~/.config/obi/config.toml (see examples/config.toml in the repo).
        Reload with `obi reload`.
      Invoked as `yabai` (a symlink to the binary), obi is a yabai-compatible CLI.
      The wifi widget needs Location access to read the network name (macOS 27.2+).
      Then:
        brew services start obi
    EOS
  end

  test do
    assert_match "usage:", shell_output("#{bin}/obi --help")
  end
end
