# Architecture

Fedora provides the base OS and security updates. Hyprland provides the Wayland session. Quickshell and Qt run MacShell, whose appearance should remain upstream-compatible. KDE applications such as Dolphin are optional; Plasma is not required. MacLock is a separate process and must pass authentication and suspend/resume tests before being enabled by default.

Use WSL 2 for editing and shell checks only; use native Linux for graphics and session testing. Do not change Windows partitions or Secure Boot for development. Use a disposable Fedora test environment. Keep package sources signed, review third-party repositories, pin tested commits and disable unreviewed shell auto-updates in distribution builds. Preserve all upstream notices. Fedora remix branding and third-party asset licenses must be reviewed before distribution.
