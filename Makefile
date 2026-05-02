SHELL := /bin/bash

.PHONY: help check networks create-vm vm-ip coolify-command mdns install-autostart uninstall-autostart

help:
	@printf '%s\n' \
		'Minicel' \
		'' \
		'Targets:' \
		'  make check                         Check Multipass and print install guidance' \
		'  make networks                      List bridgeable Multipass network interfaces' \
		'  NETWORK_INTERFACE=en0 make create-vm  Create/start the Ubuntu VM' \
		'  make vm-ip                         Print VM IP information' \
		'  make coolify-command               Print the Coolify install command' \
		'  MDNS_INTERFACE=enp0s2 make mdns     Enable minicel.local dashboard shortcut' \
		'  make install-autostart             Start the VM when this macOS user logs in' \
		'  make uninstall-autostart           Remove the login-time autostart LaunchAgent'

check:
	@./scripts/check-multipass.sh

networks:
	@./scripts/list-network-interfaces.sh

create-vm:
	@./scripts/create-coolify-vm.sh

vm-ip:
	@./scripts/print-vm-ip.sh

coolify-command:
	@./scripts/coolify-install-command.sh

mdns:
	@./scripts/enable-mdns-shortcut.sh

install-autostart:
	@./scripts/install-macos-autostart.sh

uninstall-autostart:
	@./scripts/install-macos-autostart.sh --uninstall
