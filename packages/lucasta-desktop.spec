Name:           lucasta-desktop
Version:        0.0.1
Release:        0.5%{?dist}
Summary:        Experimental Lucasta OS desktop integration
License:        MIT
URL:            https://github.com/xlucaspro123/LucastaOS
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       hyprland >= 0.55
Requires:       quickshell >= 0.3.0
Requires:       kitty
Requires:       util-linux
Requires:       qt6-qtshadertools
Requires:       fontconfig
Requires:       qt6-qtdeclarative
Requires:       qt6-qtmultimedia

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
/usr/libexec/lucasta

%changelog
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.5
- Require Qt Multimedia for original MacShell LiveWall.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.4
- Add separate appearance settings application.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.3
- Add optional user font importer and appearance settings.
* Mon Nov 30 2026 Lucasta OS contributors - 0.0.1-0.2
- Account for installed upstream license in RPM manifest.
