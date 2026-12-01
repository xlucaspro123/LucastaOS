# Graphics validation

Systemd boot run 46494036808 passed: basic.target reached, diagnostic marker emitted at 8.493951 guest seconds, power down at 9.659586. Package installation and shutdown logs include catalog, udev and kernel-install warnings; full system operation is not validated. The new Qt preview probe uses official Fedora packages and software rendering to produce a PNG of a small diagnostic QML component. It is not a screenshot of MacShell, First Setup, Hyprland or the booted VM. The next stage requires review of community RPM source and signatures before running them, and a real Wayland compositor test. ISO creation and release remain blocked.

## First Qt render

Run 46495458982 passed and uploaded artifact 15413602696 (17331-byte ZIP, SHA256 1d9219697432a7952198812bafa0e5f7a7558ba79d3a6d2e035eaa2ed6f8897f). The artifact is a standalone diagnostic Qt window, not the desktop. Weston headless Wayland client probe and BIOS diagnostic ISO builder are now added as independent experiments; both require CI confirmation. The old Kickstart preflight remains failed and is not a release base.
