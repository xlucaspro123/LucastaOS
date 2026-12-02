# Genesis boot experience

Optional late-boot animation, before First Setup or MacShell. This is a Wayland
overlay after Hyprland starts, not the kernel/Plymouth splash. It runs once per
boot session, for at most 15 seconds, or until any keyboard press. Missing assets
and failed players are nonfatal. Diagnostic boots skip it.

The supplied hand.py prints "renderer from art by @k30d" and requires
creation_ref.png. Do not redistribute either source or derived animation until
the applicable rights are established. The public repository contains only the
original integration code. For an authorized local build, use
scripts/render-genesis-boot.py HAND.py CREATION_REF.png boot/genesis.gif.
The optional GIF is staged into the desktop RPM when present. No Python,
NumPy or Pygame dependency is added to the installed desktop.

The renderer maps the entire original 19.1-second timeline to 15 seconds,
at 20 frames per second. Test the output and the keyboard skip in QEMU
before enabling it in an official image.
