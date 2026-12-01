# Genesis validation matrix

| Gate | Evidence required | Status |
|---|---|---|
| Foundation | CI Bash checks | Passed on run 46441226353 |
| Dependency metadata | Candidate versions | Passed on run 46441226271 |
| Download | Exact four candidate RPMs | Passed on run 46441226155 |
| Shell staging | Original files and license unchanged | Passed on run 46441226311 |
| Desktop overlay | CI layout and scripts | Pending |
| RPM build | rpmbuild, manifest and checksum | Pending |
| Supply chain | Reviewed source specs, keys, signatures and asset licenses | Pending |
| Install | Clean Fedora transaction | Pending |
| Session | Hyprland Lua startup, MacShell and portals | Pending |
| UI | Dock, Spotlight, widgets, blur, screenshots, audio and network | Pending |
| Recovery | Logout, restart, crash recovery and safe fallback | Pending |
| MacLock | PAM, sleep, recovery | Pending; disabled |
| ISO | UEFI boot, live session, checksum | Pending |

Never treat successful metadata/download/packaging as a validated graphical session. No release until the corresponding gates pass. Windows Bridge is opt-in and deferred.
