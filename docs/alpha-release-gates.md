# Genesis Alpha release gates

Lucasta OS maintains its Fedora base, Hyprland and original MacShell integration.
The optical diagnostic and the standalone UEFI diagnostic are separate from
the eventual interactive Live environment and installed system.

## Diagnostic artifacts
- CI reports and temporary disk images are not public installation media.
- Diagnostic auto-shutdown and seeded preferences must not ship in a normal session.
- Standalone UEFI lab uses ext4; production Btrfs remains a candidate.

## Interactive preview gate
- Confirm boot in BIOS and UEFI VMs; document Secure Boot status.
- Normal unprivileged login with PAM/logind, no diagnostic auto-shutdown.
- First setup, display, input, audio, networking and portal smoke tests.
- No enabled disk-writing installer until installation gates pass.

## Installable alpha gate
- Maintained installation backend; explicit target identity and reviewed changes.
- Fresh install and reboot on a disposable virtual disk with the ISO removed.
- Verify installed account, persistent settings, updates and bootloader.
- Dual boot is a separate gate: preservation tests and recovery documentation.
- Review third-party RPM provenance, MacShell license and bundled assets.
- Publish checksums, exact sources, known issues and recovery guidance.
- Do not represent experimental or unsigned artifacts as production-ready.

No checklist item is a claim of successful testing; record CI run links and
manual test evidence before marking any release gate complete.
