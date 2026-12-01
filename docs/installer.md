# Genesis installer — prototype

Spanish novice-oriented wizard, simulated 240 GB of available space, synchronized slider and editable numeric input, constrained allocation and explicit review. No disk discovery, privileged process, formatting, resizing or installation backend. The remaining space is unallocated in the example, not a claim about Windows free space.

Future implementation: use a maintained installation backend (evaluate Fedora Anaconda), discover storage read-only, distinguish partition, filesystem and free space, account for UEFI/EFI, encryption, recovery partitions and existing operating systems. Never assume a filesystem can shrink or that free filesystem space is unallocated disk space. Default to preserving existing systems. Require backups, explicit disk identity and an exact change review before any write. Test only against disposable virtual disks before enabling any real installation path. Do not ship the simulator as a working installer.
