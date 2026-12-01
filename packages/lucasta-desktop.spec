Name:           lucasta-desktop
Version:        0.0.1
Release:        0.8%{?dist}
Summary:        Experimental Lucasta OS desktop integration
License:        MIT
URL:            https://github.com/xlucaspro123/LucastaOS
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       hyprland >= 0.55
Requires:       hyprland-guiutils
Requires:       xdg-desktop-portal-gtk
Requires:       quickshell >= 0.3.0
Requires:       kitty
Requires:       util-linux
Requires:       qt6-qtshadertools
Requires:       fontconfig
Requires:       qt6-qtdeclarative
Requires:       qt6-qtmultimedia
Requires:       qt6-qtwayland
Requires:       qt6-qtsvg
Requires:       xdg-utils
Requires:       upower
Requires:       pipewire-utils
Requires:       wireplumber
Recommends:     wl-clipboard
Recommends:     libnotify
Recommends:     grim
Recommends:     slurp

%description
Experimental desktop session integrating original MacShell on Fedora.
Not a validated desktop or an installer.

%prep
%setup -q

%build

%install
mkdir -p %{buildroot}
cp -a usr %{buildroot}/

%files
%license /usr/share/licenses/macshell/LICENSE
/usr/share/lucasta
/usr/share/wayland-sessions/lucasta.desktop
/usr/share/applications/lucasta-fonts.desktop
/usr/share/applications/lucasta-installer.desktop
/usr/libexec/lucasta

%changelog
* Tue Dec 01 2026 Lucasta OS contributors - 0.0.1-0.8
- Declare upstream MacShell runtime dependencies in RPM metadata.
* Tue Dec 01 2026 Lucasta OS contributors - 0.0.1-0.7
- Include non-destructive installer simulation.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.6
- Use upstream session launcher and require graphical utilities and GTK portal.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.5
- Require Qt Multimedia for original MacShell LiveWall.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.4
- Add separate appearance settings application.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.3
- Add optional user font importer and appearance settings.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.2
- Account for installed upstream license in RPM manifest.
