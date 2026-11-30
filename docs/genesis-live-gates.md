# Genesis Live integration gates

Validated independently: Fedora kernel, systemd, Qt and Weston Wayland client. Diagnostic ISO run 46501432757 failed at mformat; mtools has been added. The actual Lucasta session and ISO are not yet validated.

Community RPMs must pass isolated signature and metadata inspection, independent signing-key provenance review, source/build review and dependency review before execution. A signature matching a key retrieved from the same server does not establish publisher trust. The candidate audit does not install these RPMs. Record exact approved NEVRAs and SHA256 before integration.

Next integration: assemble Fedora base with reviewed dependencies, build local desktop RPM, run Hyprland and MacShell as non-root in a disposable VM, capture first setup and session logs, then construct and test a Live image. Keep SELinux enforcing, official package verification enabled, no unattended disk partitioning. Windows Bridge is deferred until after Live.
