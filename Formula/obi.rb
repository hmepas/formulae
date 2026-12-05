class Obi < Formula
  desc "Tiling window manager and status bar for macOS, no SIP changes"
  homepage "https://github.com/hmepas/obi"
  # Prebuilt and signed by obi's scripts/package.sh with the static "obi Code Signing"
  # certificate, so Accessibility/Location grants survive upgrades. Homebrew's build sandbox
  # cannot read the login keychain, so a source build here could only sign ad hoc.
  url "https://github.com/hmepas/obi/releases/download/v0.2.0/obi-0.2.0-arm64.zip"
  sha256 "953f8975942ff7459d9b5ca99ad01599d4d6b98ec25ce8e0ca89ccf2a63f888a"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    prefix.install "obi.app"
    # Location access (needed for the Wi-Fi name) is only granted to app bundles started by
    # their real path, so bin/obi is an exec script rather than a symlink.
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
