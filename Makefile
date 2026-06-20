# Lennert's NixOS Edition — demo entrypoints
# These targets only build or run the KVM demo VM. They never activate bare metal.

.PHONY: help check build-vm run-vm run-vm-nested run-vm-ssh run-vm-headless clean build-vm-check

HOST := ff-nixos-replica-vm
FLAKE := .#$(HOST)
RUNNER := ./result/bin/run-$(HOST)-vm

# Use the system nixos-rebuild if available; otherwise fetch it transiently via nix.
NIXOS_REBUILD := $(shell command -v nixos-rebuild 2>/dev/null || echo "nix run nixpkgs#nixos-rebuild --")

help:
	@echo "Lennert's NixOS Edition — demo targets"
	@echo ""
	@echo "  make check           - run StateDD hygiene checks"
	@echo "  make build-vm        - build the KVM demo VM (no bare-metal activation)"
	@echo "  make run-vm          - launch the VM with desktop/VNC mode"
	@echo "  make run-vm-nested   - launch the VM with nested-virt CPU passthrough"
	@echo "  make run-vm-ssh      - launch the VM headless with SSH forwarding only"
	@echo "  make run-vm-headless - launch the VM headless with VNC and monitor socket"
	@echo "  make clean           - remove ./result symlink (does not delete the Nix store)"
	@echo ""
	@echo "All targets operate only on the KVM demo host '$(HOST)'."

check:
	python3 scripts/check_state_docs.py --bootstrap-gate

build-vm:
	$(NIXOS_REBUILD) build-vm --flake $(FLAKE)

run-vm: build-vm-check
	./scripts/run-vm-desktop.sh

run-vm-nested: build-vm-check
	./scripts/run-vm-nested.sh

run-vm-ssh: build-vm-check
	./scripts/run-vm-ssh.sh

run-vm-headless: build-vm-check
	./scripts/run-vm-headless.sh

clean:
	@echo "Removing ./result symlink..."
	@rm -f ./result

# Internal helper: fail clearly if the VM runner does not exist.
build-vm-check:
	@if [[ ! -x "$(RUNNER)" ]]; then \
		echo "Error: VM runner not found at $(RUNNER)"; \
		echo "Build it first with: make build-vm"; \
		exit 1; \
	fi
