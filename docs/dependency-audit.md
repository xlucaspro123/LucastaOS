# Dependency audit — 2026-11-30

[Foundation run #2](https://github.com/xlucaspro123/LucastaOS/actions/runs/46436925234): static checks and both Fedora audits passed. Audit success means the queries ran, not that the desktop is compatible.

| Package | Fedora 44 | Fedora 45 | Required |
|---|---|---|---|
| Hyprland | Not found | Not found | >=0.55 |
| Quickshell | 0.2.1 snapshot | 0.2.1 snapshot | >=0.3.0 |
| Qt base | 6.11.2 | 6.11.2 | >=6.5 |
| Hyprlock | Not found | Not found | PAM stack for MacLock |

## Candidate sources (not approved)

- https://copr.fedorainfracloud.org/coprs/sdegler/hyprland/
- https://copr.fedorainfracloud.org/coprs/errornointernet/quickshell/
- https://copr.fedorainfracloud.org/coprs/ashbuk/Hyprland-Fedora/

Compare metadata for both Fedora versions before installing anything. Review source RPM specs, signing keys, build provenance, license notices, transitive dependencies and Qt ABI compatibility. Never disable signature checking or SELinux to make a build work. Do not mix Hyprland library stacks from different repositories. Pin tested RPM versions and MacShell commit before ISO construction. Keep the original shell unchanged. Fedora 45 is a provisional candidate, not a validated base.
