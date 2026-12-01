# Genesis Live readiness

Package inspection passed: https://github.com/xlucaspro123/LucastaOS/actions/runs/46454830962. QML, shader and SVG comparisons, original license and executable launcher checks passed. This does not test the desktop session.

The live preflight workflow tests availability of Fedora kickstart tooling and attempts to flatten and validate the packaged official Workstation live base. Workstation is a reference input, not the chosen Lucasta desktop; its GNOME packages must not be inherited blindly. If its path or package is unavailable, inspect the official Fedora release kickstart sources. Before producing a Lucasta image, select an appropriate minimal live base, add the reviewed desktop package and login manager, confirm the package transaction, test the Hyprland session, review third-party signing keys and asset licensing, and validate the final Kickstart. No ISO or installation is authorized by this preflight.
