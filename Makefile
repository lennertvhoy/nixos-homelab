# Lennert's NixOS Edition — demo entrypoints
# These targets only build or run the KVM demo VM. They never activate bare metal.

.PHONY: help check build-vm run-vm run-vm-nested run-vm-ssh run-vm-headless clean build-vm-check \
        switch install-baremetal format-disk docs-portal test-vm-smoke test-fast test-vm-boot test-all \
        update-lock update-check update-build-vm update-test-vm update-promote \
        vm-persistent-create vm-persistent-start vm-persistent-stop vm-persistent-rebuild vm-persistent-delete vm-persistent-status \
        try-vm try-vm-start try-vm-status try-vm-stop try-vm-reset

HOST := ff-nixos-replica-vm
FLAKE := .\#$(HOST)
RUNNER := ./result/bin/run-$(HOST)-vm
APPROVAL_FILE := .human-approved-baremetal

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
	@echo "  make test-vm-smoke   - run the host-side VM smoke test foundation"
	@echo "  make docs-portal     - serve local documentation on 127.0.0.1:8088"
	@echo "  make update-lock     - update flake.lock (review diff before committing)"
	@echo "  make clean           - remove ./result symlink (does not delete the Nix store)"
	@echo ""
	@echo "Try-it targets (persistent libvirt VM):"
	@echo "  make try-vm          - create, start, and show status of the persistent VM"
	@echo "  make try-vm-start    - start the persistent VM and wait for SSH"
	@echo "  make try-vm-status   - show persistent VM state and access paths"
	@echo "  make try-vm-stop     - gracefully shut down the persistent VM"
	@echo "  make try-vm-reset    - stop, delete, recreate, and start the persistent VM"
	@echo ""
	@echo "Guarded targets (refused by default):"
	@echo "  make switch"
	@echo "  make install-baremetal"
	@echo "  make format-disk"
	@echo ""
	@echo "All runnable targets operate only on the KVM demo host '$(HOST)'."
	@echo "Dangerous targets require a human-created '$(APPROVAL_FILE)' file and still only print next steps."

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

# Local documentation portal on a safe localhost port.
docs-portal:
	python3 scripts/serve-docs.py

# Persistent libvirt test VM for manual graphical/SSH testing.
vm-persistent-create:
	./scripts/vm-persistent-create.sh

vm-persistent-start:
	./scripts/vm-persistent-start.sh

vm-persistent-stop:
	./scripts/vm-persistent-stop.sh

vm-persistent-rebuild:
	./scripts/vm-persistent-rebuild.sh

vm-persistent-delete:
	./scripts/vm-persistent-delete.sh

vm-persistent-status:
	./scripts/vm-persistent-status.sh

# Try-it aliases for the persistent libvirt VM.
# These are safe, repo-controlled wrappers around the existing scripts.
try-vm: build-vm
	./scripts/vm-persistent-create.sh
	./scripts/vm-persistent-start.sh
	./scripts/vm-persistent-status.sh

try-vm-start:
	./scripts/vm-persistent-start.sh

try-vm-status:
	./scripts/vm-persistent-status.sh

try-vm-stop:
	./scripts/vm-persistent-stop.sh

try-vm-reset:
	@echo "This will stop, delete, recreate, and start the persistent VM."
	@echo "The disk at ~/.local/share/libvirt/images/ff-nixos-replica-vm-persistent.qcow2 will be removed."
	@read -p "Type 'reset' to continue: " confirm; \
	if [[ "$$confirm" != "reset" ]]; then \
		echo "Aborted."; \
		exit 1; \
	fi
	./scripts/vm-persistent-stop.sh || true
	./scripts/vm-persistent-delete.sh --yes
	./scripts/vm-persistent-create.sh
	./scripts/vm-persistent-start.sh

# Update the lockfile. The diff should be reviewed before committing.
update-lock:
	nix flake update

# Run hygiene and flake checks before any build.
update-check: check
	nix flake check

# Build the VM as part of the safe update workflow.
update-build-vm: build-vm

# Boot-test the VM as part of the safe update workflow.
update-test-vm: test-vm-boot

# Print the promotion checklist; does not push automatically.
update-promote:
	@echo ""
	@echo "Promotion checklist for Lennert's NixOS Edition"
	@echo "==============================================="
	@echo "Review and check off each item before pushing:"
	@echo ""
	@echo "  [ ] make update-check passed"
	@echo "  [ ] make update-build-vm passed"
	@echo "  [ ] make update-test-vm passed (or manual VM boot succeeded)"
	@echo "  [ ] flake.lock diff reviewed (if make update-lock was used)"
	@echo "  [ ] StateDD files updated if truth changed"
	@echo "  [ ] Evidence captured for user-facing claims"
	@echo "  [ ] Worktree is clean"
	@echo ""
	@echo "When ready, commit and push manually:"
	@echo ""
	@echo "  git add -A"
	@echo "  git commit -m \"feat(...): describe the change\""
	@echo "  git push origin main"
	@echo ""

# Host-side smoke test foundation. Does not boot the VM by default.
test-vm-smoke:
	./scripts/test-vm-smoke.sh

# Alias for the fast host-side test.
test-fast: test-vm-smoke

# Automated VM boot test: build, boot, SSH checks, shutdown, cleanup.
test-vm-boot:
	./scripts/test-vm-boot.sh

# Run all available tests (fast host-side + VM boot).
test-all: test-fast test-vm-boot

# Internal helper: fail clearly if the VM runner does not exist.
build-vm-check:
	@if [[ ! -x "$(RUNNER)" ]]; then \
		echo "Error: VM runner not found at $(RUNNER)"; \
		echo "Build it first with: make build-vm"; \
		exit 1; \
	fi

# -----------------------------------------------------------------------------
# Dangerous targets are guarded. They refuse by default and never perform
# destructive actions, even when an approval file exists.
# -----------------------------------------------------------------------------

guard-check:
	@if [[ ! -f "$(APPROVAL_FILE)" ]]; then \
		echo ""; \
		echo "ERROR: This target is guarded and refused by default."; \
		echo ""; \
		echo "Reason: activating this NixOS configuration on bare metal or formatting disks"; \
		echo "can destroy data. This repository is designed to be safe to clone and build"; \
		echo "in a KVM VM without risking the host."; \
		echo ""; \
		echo "To proceed past this guard, create a human approval file:"; \
		echo ""; \
		echo "  touch $(APPROVAL_FILE)"; \
		echo ""; \
		echo "Then re-run the target. The target will still only print the next manual steps"; \
		echo "and will NOT perform any destructive action automatically."; \
		echo ""; \
		exit 1; \
	fi

switch: guard-check
	@echo ""
	@echo "Guard passed: $(APPROVAL_FILE) exists."
	@echo ""
	@echo "This target does NOT run 'nixos-rebuild switch' for you."
	@echo "If you are inside the VM and want to switch the VM, run manually:"
	@echo ""
	@echo "  sudo nixos-rebuild switch --flake $(FLAKE)"
	@echo ""
	@echo "If you are on bare metal, stop and confirm you have:"
	@echo "  1. A backup target and restore plan."
	@echo "  2. NixOS installation media ready."
	@echo "  3. Explicit human approval from Lennert."
	@echo ""

install-baremetal: guard-check
	@echo ""
	@echo "Guard passed: $(APPROVAL_FILE) exists."
	@echo ""
	@echo "This target does NOT install NixOS on bare metal."
	@echo "Manual steps include disk partitioning, bootloader installation, and"
	@echo "'nixos-install --flake $(FLAKE)'. See docs/TRY_IT_IN_KVM.md and"
	@echo "docs/BACKUP_AND_ROLLBACK.md before proceeding."
	@echo ""

format-disk: guard-check
	@echo ""
	@echo "Guard passed: $(APPROVAL_FILE) exists."
	@echo ""
	@echo "This target does NOT format any disk."
	@echo "Choose the correct disk label (e.g., /dev/nvme0n1) and run the formatting"
	@echo "command manually only after verifying backups. No automated disk formatting"
	@echo "is provided by this Makefile."
	@echo ""
