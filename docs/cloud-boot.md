# Cloud boot probe

Live tools audit run 46482961321 passed syntax validation and confirmed Lorax, Lorax LMC NoVirt, livecd-tools, Anaconda, dracut-live, kernel and xorriso availability in Fedora 45. The runner reported 87 GiB free and no KVM device inside the Fedora container. Forge main is a retirement notice, not a usable release base. Stop treating that source as a candidate.

The independent cloud boot probe runs QEMU/OVMF with TCG on the Ubuntu runner, no guest network, no guest disk or host disk passthrough, a disposable firmware variable file and bounded execution. It verifies firmware serial output only, not a Lucasta boot. If successful, extend to a reviewed Fedora live image in a disposable VM. Do not disable signatures or SELinux; community package provenance and graphical testing remain unresolved.
