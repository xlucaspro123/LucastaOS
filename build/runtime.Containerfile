FROM fedora:45
COPY scripts /src/scripts
COPY packages /src/packages
COPY configs /src/configs
COPY setup /src/setup
WORKDIR /src
RUN dnf -y install git rpm-build tar gzip findutils gnupg2 curl rpm python3 dbus-daemon grim mesa-dri-drivers qt6-qtwayland qt6-qtshadertools kitty shadow-utils && mkdir /tmp/candidates && bash scripts/audit-candidate-rpms.sh /tmp/candidates && bash scripts/verify-runtime-inputs.sh /tmp/candidates/rpms /tmp/candidates/candidate-key.gpg
# Experimental only: candidate key consistency verified, not release trust approval.
# Install exact local RPMs, resolving dependencies only from official Fedora repositories.
RUN rpm --import /tmp/candidates/candidate-key.gpg && dnf -y --setopt=localpkg_gpgcheck=1 install /tmp/candidates/rpms/hyprland-*.rpm /tmp/candidates/rpms/quickshell-*.rpm /tmp/candidates/rpms/xdg-desktop-portal-hyprland-*.rpm
RUN revision=$(sed -n 's/^commit=//p' packages/macshell.lock) && git init -q /tmp/macshell && git -C /tmp/macshell fetch --depth=1 https://github.com/xlucaspro123/MacShell-For-LucastaOS.git "$revision" && git -C /tmp/macshell checkout --detach FETCH_HEAD && bash scripts/build-desktop-rpm.sh /tmp/macshell /tmp/local-rpm && rpm -i /tmp/local-rpm/*.rpm && useradd -m -u 10001 genesis && install -d -o genesis -g genesis -m 0700 /home/genesis/runtime /home/genesis/results
USER genesis
ENV HOME=/home/genesis XDG_RUNTIME_DIR=/home/genesis/runtime
CMD ["dbus-run-session","--","timeout","120s","bash","/src/scripts/desktop-runtime-probe.sh","/home/genesis/results"]
