# Fedora-only smoke-test recipe. NOT for installation on a physical computer.
# All storage directives are intentionally absent.
lang en_US.UTF-8
keyboard us
timezone UTC --utc
rootpw --lock
selinux --enforcing
firewall --enabled
%packages
@core
kernel
dracut-live
systemd
NetworkManager
%end
