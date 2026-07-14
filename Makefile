# Lennert's NixOS Edition — demo entrypoints
# These targets only build or run the KVM demo VM. They never activate bare metal.

.PHONY: help check build-vm run-vm run-vm-nested run-vm-ssh run-vm-headless clean build-vm-check \
        switch switch-host install install-baremetal format-disk \
        docs-portal test-vm-smoke test-fast test-vm-boot test-all \
        update-lock update-check update-build-vm update-test-vm update-promote \
        vm-persistent-create vm-persistent-start vm-persistent-stop vm-persistent-rebuild vm-persistent-delete vm-persistent-status \
        vm-virt-manager \
        try-vm try-vm-start try-vm-status try-vm-stop try-vm-reset \
        build-host-dry-run eval-host safety-check migration-readiness

HOST := ff-nixos-replica-vm
FLAKE := .\#$(HOST)
RUNNER := ./result/bin/run-$(HOST)-vm
GUARD := python3 scripts/guard_action.py

# Use the system nixos-rebuild if available; otherwise fetch it transiently via nix.
NIXOS_REBUILD := $(shell command -v nixos-rebuild 2>/dev/null || echo "nix run nixpkgs#nixos-rebuild --")

help:
	@echo "Lennert's NixOS Edition — safe demo targets"
	@echo ""
	@echo "Safe VM/test targets:"
	@echo "  make build-vm             - build the KVM demo VM"
	@echo "  make run-vm               - launch the VM with desktop/VNC mode"
	@echo "  make run-vm-nested        - launch the VM with nested-virt CPU passthrough"
	@echo "  make run-vm-ssh           - launch the VM headless with SSH forwarding only"
	@echo "  make run-vm-headless      - launch the VM headless with VNC and monitor socket"
	@echo "  make try-vm               - create, start, and show status of the persistent VM"
	@echo "  make vm-virt-manager      - open virt-manager on the persistent NixOS VM"
	@echo "  make test-vm-smoke        - run the host-side VM smoke test foundation"
	@echo "  make test-vm-boot         - build, boot, and shutdown the VM automatically"
	@echo ""
	@echo "Safe inspect/dry-run targets:"
	@echo "  make safety-check         - run the safety guard policy check"
	@echo "  make migration-readiness  - report migration readiness (text)"
	@echo "  make build-host-dry-run   - dry-run build for the current host"
	@echo "  make eval-host            - evaluate the flake for the current host"
	@echo "  make docs-portal          - serve local documentation on 127.0.0.1:8088"
	@echo "  make check                - run StateSpec hygiene checks"
	@echo ""
	@echo "Update workflow targets:"
	@echo "  make update-lock          - update flake.lock (review diff before committing)"
	@echo "  make update-check         - run StateSpec hygiene + nix flake check"
	@echo "  make update-build-vm      - build the KVM demo VM"
	@echo "  make update-test-vm       - boot-test the VM"
	@echo "  make update-promote       - print the promotion checklist"
	@echo ""
	@echo "Guarded targets (refused by default):"
	@echo "  make switch"
	@echo "  make switch-host"
	@echo "  make install"
	@echo "  make install-baremetal"
	@echo "  make format-disk"
	@echo ""
	@echo "All runnable targets operate only on the KVM demo host '$(HOST)' unless guarded."
	@echo "Dangerous targets require a scoped approval file under .local-approvals/"
	@echo "and still only print next steps. See docs/INSTALL_SAFETY.md."

check:
	python3 scripts/check_state_docs.py --bootstrap-gate

# Safety policy check: runs without any approval.
safety-check:
	$(GUARD) --action safety-check
	@echo ""
	@echo "Safety policy state:"
	@echo "  .local-approvals/ directory: $(if $(wildcard .local-approvals/),present,absent)"
	@echo "  guarded actions require scoped approval"
	@echo "  see docs/INSTALL_SAFETY.md"

# Migration readiness report (text).
migration-readiness:
	lennert-migration-readiness

# Dry-run build for the current host. Does not switch.
build-host-dry-run:
	@echo "Dry-run build for host $(HOST). No system switch will occur."
	$(NIXOS_REBUILD) build --dry-run --flake $(FLAKE)

# Evaluate the flake without building.
eval-host:
	@echo "Evaluating flake $(FLAKE)..."
	nix flake eval --json $(FLAKE)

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

# Open virt-manager focused on the persistent NixOS VM.
vm-virt-manager:
	./scripts/vm-virt-manager-show.sh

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
	@echo "  [ ] StateSpec files updated if truth changed"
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

# Internal helper: guard a dangerous action.
# Usage: $(call guard,switch) or $(call guard,format-disk,/dev/nvme0n1)
define guard
	@$(GUARD) --action $(1) --host $(HOST) $(if $(2),--disk $(2))
endef

switch:
	$(call guard,switch)
	@echo ""
	@echo "Guard passed. This target does NOT run 'nixos-rebuild switch'."
	@echo "If you are inside the VM and want to switch the VM, run manually:"
	@echo ""
	@echo "  sudo nixos-rebuild switch --flake $(FLAKE)"
	@echo ""
	@echo "If you are on bare metal, stop and confirm you have:"
	@echo "  1. A backup target and restore plan."
	@echo "  2. NixOS installation media ready."
	@echo "  3. Explicit human approval from Lennert."
	@echo ""

switch-host:
	$(call guard,switch-host)
	@echo ""
	@echo "Guard passed. This target does NOT run 'nixos-rebuild switch' on the host."
	@echo "Run manually only after verifying backups and approval:"
	@echo ""
	@echo "  sudo nixos-rebuild switch --flake $(FLAKE)"
	@echo ""

install: install-baremetal

install-baremetal:
	$(call guard,install-baremetal)
	@echo ""
	@echo "Guard passed. This target does NOT install NixOS on bare metal."
	@echo "Manual steps include disk partitioning, bootloader installation, and"
	@echo "'nixos-install --flake $(FLAKE)'. See docs/TRY_IT_IN_KVM.md,"
	@echo "docs/INSTALL_SAFETY.md, and docs/BACKUP_AND_ROLLBACK.md before proceeding."
	@echo ""

# Disk-destructive target requires explicit DISK=... and a matching approval file.
format-disk:
ifndef DISK
	@echo "ERROR: format-disk requires an explicit disk, e.g. DISK=/dev/nvme0n1"
	@exit 1
endif
	$(call guard,format-disk,$(DISK))
	@echo ""
	@echo "Guard passed. This target does NOT format any disk."
	@echo "Choose the correct disk label (you passed DISK=$(DISK)) and run the formatting"
	@echo "command manually only after verifying backups. No automated disk formatting"
	@echo "is provided by this Makefile."
	@echo ""
