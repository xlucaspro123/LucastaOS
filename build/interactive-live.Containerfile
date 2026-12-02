FROM genesis-qemu:latest
USER root
# Separate interactive prototype from the automatic diagnostic session.
RUN dnf -y install sddm NetworkManager dolphin fontconfig dejavu-sans-fonts papirus-icon-theme qt6-qtdeclarative qt6-qtsvg upower polkit xdg-utils pipewire-utils wl-clipboard slurp libnotify && dnf clean all
RUN rm -f /etc/systemd/system/multi-user.target.wants/genesis-guest.service /etc/systemd/system/genesis-guest.target.wants/genesis-guest.service /etc/systemd/system/genesis-guest.service /etc/systemd/system/genesis-guest.target /usr/local/bin/genesis-guest-root /usr/local/bin/genesis-guest && rm -f /etc/systemd/system/default.target && systemctl set-default graphical.target && systemctl enable sddm.service
# Disposable live account only; no passwordless sudo, no installer writes.
RUN install -d -m 0755 /etc/sddm.conf.d && printf '%s\n' '[Autologin]' 'User=genesis' 'Session=lucasta.desktop' 'Relogin=false' > /etc/sddm.conf.d/90-genesis-live.conf && test -f /usr/share/wayland-sessions/lucasta.desktop && passwd -l genesis && rm -rf /home/genesis/.config/lucasta
# Keep networking disabled by default in this unreviewed prototype.
RUN systemctl disable NetworkManager.service || true
# Remove inherited OCI markers: logind and getty must see a VM, not Docker.
RUN rm -f /.dockerenv /run/.containerenv && truncate -s 0 /etc/machine-id && install -d /etc/modules-load.d && printf 'virtio_gpu\n' > /etc/modules-load.d/genesis-gpu.conf
# Probe is inert unless the test VM explicitly requests it on its kernel command line.
COPY scripts/interactive-live-probe.sh /usr/local/bin/genesis-interactive-probe
RUN chmod 0755 /usr/local/bin/genesis-interactive-probe && printf '%s\n' '[Unit]' 'Description=Genesis interactive session smoke probe' 'After=sddm.service' 'ConditionKernelCommandLine=genesis.interactive_test=1' '[Service]' 'Type=oneshot' 'ExecStart=/usr/local/bin/genesis-interactive-probe' 'TimeoutStartSec=900' 'StandardOutput=journal+console' 'StandardError=journal+console' '[Install]' 'WantedBy=multi-user.target' > /etc/systemd/system/genesis-interactive-probe.service && systemctl enable genesis-interactive-probe.service
COPY scripts/macshell-fedora-check.sh /usr/local/bin/genesis-macshell-check
RUN bash /usr/local/bin/genesis-macshell-check

# Use compressed RAM swap instead of adding swap I/O to mechanical disks.
# Fedora's zram generator enables the device at boot; no physical swap is created.
RUN dnf -y install zram-generator-defaults && dnf clean all && install -d /etc/systemd/zram-generator.conf.d && printf '%s\n' '[zram0]' 'zram-size = min(ram / 2, 4096)' 'compression-algorithm = lz4' > /etc/systemd/zram-generator.conf.d/90-lucasta.conf
