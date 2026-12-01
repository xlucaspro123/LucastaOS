FROM fedora:45
COPY scripts /src/scripts
COPY packages /src/packages
COPY configs /src/configs
COPY setup /src/setup
COPY installer /src/installer
WORKDIR /src
RUN dnf -y install git rpm-build rpm-sign tar gzip findutils gnupg2 curl rpm python3 dbus-daemon grim weston mesa-dri-drivers mesa-libEGL mesa-libgbm qt6-qtwayland qt6-qtshadertools qt6-qtmultimedia pipewire pipewire-pulseaudio wireplumber xdg-desktop-portal-gtk kitty shadow-utils pipewire-utils xdg-utils qt6-qtsvg upower wl-clipboard slurp libnotify && mkdir /tmp/candidates && bash scripts/audit-candidate-rpms.sh /tmp/candidates && bash scripts/verify-runtime-inputs.sh /tmp/candidates/rpms /tmp/candidates/candidate-key.gpg
# Experimental only: candidate key consistency verified, not release trust approval.
# Experimental dependency resolution: restrict the signed COPR to named library families.
# Transitive libraries are not yet hash-pinned or independently reviewed; never release this image.
RUN rpm --import /tmp/candidates/candidate-key.gpg && dnf -y --repofrompath=runtime-candidate,https://download.copr.fedorainfracloud.org/results/nett00n/hyprland/fedora-45-x86_64/ --setopt=runtime-candidate.gpgcheck=1 --setopt=runtime-candidate.gpgkey=file:///tmp/candidates/candidate-key.gpg --setopt=runtime-candidate.includepkgs='aquamarine*,hyprgraphics*,hyprutils*,hyprwire*,hyprtoolkit*,cpptrace*,hyprlang*,hyprcursor*,hyprwayland-scanner*,hyprland-guiutils*' --setopt=localpkg_gpgcheck=1 install hyprland-guiutils /tmp/candidates/rpms/hyprland-*.rpm /tmp/candidates/rpms/quickshell-*.rpm /tmp/candidates/rpms/xdg-desktop-portal-hyprland-*.rpm && command -v start-hyprland && rpm -q hyprland-guiutils xdg-desktop-portal-gtk && rpm -qa --qf '%{NAME} %{VERSION}-%{RELEASE}.%{ARCH}\n' | sort > /tmp/runtime-package-manifest.txt
RUN revision=$(sed -n 's/^commit=//p' packages/macshell.lock) && git init -q /tmp/macshell && git -C /tmp/macshell fetch --depth=1 https://github.com/xlucaspro123/MacShell-For-LucastaOS.git "$revision" && git -C /tmp/macshell checkout --detach FETCH_HEAD && bash scripts/build-desktop-rpm.sh /tmp/macshell /tmp/local-rpm && bash scripts/sign-experimental-rpm.sh /tmp/local-rpm && rpm -i /tmp/local-rpm/*.rpm && useradd -m -u 10001 genesis && install -d -o genesis -g genesis -m 0700 /home/genesis/runtime /home/genesis/results
USER genesis
ENV HOME=/home/genesis XDG_RUNTIME_DIR=/home/genesis/runtime
CMD ["dbus-run-session","--","timeout","120s","bash","/src/scripts/desktop-runtime-probe.sh","/home/genesis/results"]
