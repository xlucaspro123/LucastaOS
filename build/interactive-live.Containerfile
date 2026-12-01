FROM genesis-qemu:latest
USER root
# Separate interactive prototype from the automatic diagnostic session.
RUN dnf -y install sddm NetworkManager dolphin fontconfig dejavu-sans-fonts papirus-icon-theme && dnf clean all
RUN rm -f /etc/systemd/system/multi-user.target.wants/genesis-guest.service /etc/systemd/system/genesis-guest.target.wants/genesis-guest.service /etc/systemd/system/genesis-guest.service /etc/systemd/system/genesis-guest.target /usr/local/bin/genesis-guest-root /usr/local/bin/genesis-guest && rm -f /etc/systemd/system/default.target && systemctl set-default graphical.target && systemctl enable sddm.service
# Disposable live account only; no passwordless sudo, no installer writes.
RUN install -d -m 0755 /etc/sddm.conf.d && printf '%s\n' '[Autologin]' 'User=genesis' 'Session=lucasta.desktop' 'Relogin=false' > /etc/sddm.conf.d/90-genesis-live.conf && test -f /usr/share/wayland-sessions/lucasta.desktop && passwd -l genesis && rm -rf /home/genesis/.config/lucasta
# Keep networking disabled by default in this unreviewed prototype.
RUN systemctl disable NetworkManager.service || true
