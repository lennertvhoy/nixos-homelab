#!/usr/bin/env bash
set -euo pipefail

# test-vm-boot.sh — automated VM boot test.
#
# Builds are not performed here; the caller must run `make build-vm` first so
# that ./result/bin/run-ff-nixos-replica-vm-vm exists.
#
# Environment overrides:
#   VM_BOOT_SSH_PORT    SSH forwarding port on the host (default: 2222)
#   VM_BOOT_MAX_WAIT    Seconds to wait for SSH readiness (default: 180)
#   VM_BOOT_LOG_DIR     Directory for console/monitor logs (default: /tmp)

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

RUNNER="./result/bin/run-ff-nixos-replica-vm-vm"
SSH_PORT="${VM_BOOT_SSH_PORT:-2222}"
SSH_USER="ff"
SSH_HOST="localhost"
SSH_OPTS=(-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5)
SSH_PASSWORD="changeme"
MAX_WAIT="${VM_BOOT_MAX_WAIT:-180}"
WAIT_INTERVAL=2
LOG_DIR="${VM_BOOT_LOG_DIR:-/tmp}"
CONSOLE_LOG="$LOG_DIR/lennert-test-vm-boot-console.log"
PIDFILE="$LOG_DIR/lennert-test-vm-boot.pid"
MONITOR_SOCKET="$LOG_DIR/lennert-test-vm-boot.monitor"

PASS=0
FAIL=0

pass() {
  echo "  PASS: $1"
  PASS=$((PASS + 1))
}

fail() {
  echo "  FAIL: $1"
  FAIL=$((FAIL + 1))
}

usage() {
  cat <<EOF
Usage: scripts/test-vm-boot.sh [OPTIONS]

Automated VM boot test for ff-nixos-replica-vm.

Requires ./result/bin/run-ff-nixos-replica-vm-vm (build first with make build-vm).

Environment overrides:
  VM_BOOT_SSH_PORT   SSH forwarding port (default: 2222)
  VM_BOOT_MAX_WAIT   Max seconds to wait for SSH (default: 180)
  VM_BOOT_LOG_DIR    Directory for logs (default: /tmp)

Examples:
  scripts/test-vm-boot.sh
  VM_BOOT_SSH_PORT=2223 VM_BOOT_MAX_WAIT=240 scripts/test-vm-boot.sh
EOF
}

for arg in "$@"; do
  case "$arg" in
    --help|-h)
      usage
      exit 0
      ;;
  esac
done

if [[ ! -x "$RUNNER" ]]; then
  echo "ERROR: VM runner not found at $RUNNER" >&2
  echo "Build first with: make build-vm" >&2
  exit 1
fi

# Remove stale artifacts from previous runs.
rm -f "$CONSOLE_LOG" "$PIDFILE" "$MONITOR_SOCKET"

shutdown_vm() {
  echo "Shutting down VM..."
  if [[ -S "$MONITOR_SOCKET" ]]; then
    # Graceful ACPI shutdown via QEMU monitor.
    echo "system_powerdown" | socat - "UNIX-CONNECT:$MONITOR_SOCKET" >/dev/null 2>&1 || true
    # Give the VM time to power off.
    for _ in $(seq 1 30); do
      if [[ ! -f "$PIDFILE" ]] || ! kill -0 "$(cat "$PIDFILE" 2>/dev/null || echo 0)" 2>/dev/null; then
        echo "VM shut down cleanly."
        return 0
      fi
      sleep 2
    done
  fi

  # Fallback: terminate the QEMU process.
  if [[ -f "$PIDFILE" ]]; then
    local pid
    pid="$(cat "$PIDFILE" 2>/dev/null || true)"
    if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
      echo "Sending SIGTERM to QEMU process $pid..."
      kill "$pid" 2>/dev/null || true
      sleep 3
      if kill -0 "$pid" 2>/dev/null; then
        echo "Sending SIGKILL to QEMU process $pid..."
        kill -9 "$pid" 2>/dev/null || true
      fi
    fi
  fi
}

cleanup() {
  shutdown_vm
  rm -f "$PIDFILE" "$MONITOR_SOCKET"
}
trap cleanup EXIT

# Make sure no other test VM is using the requested SSH port.
if lsof -i ":$SSH_PORT" >/dev/null 2>&1 || ss -tln 2>/dev/null | grep -q ":$SSH_PORT "; then
  echo "ERROR: port $SSH_PORT is already in use. Set VM_BOOT_SSH_PORT to a free port." >&2
  exit 1
fi

export QEMU_NET_OPTS="hostfwd=tcp::${SSH_PORT}-:22"
export QEMU_OPTS="-display none -daemonize -pidfile ${PIDFILE} -serial file:${CONSOLE_LOG} -monitor unix:${MONITOR_SOCKET},server,nowait"

echo "Automated VM boot test"
echo "======================"
echo "Runner:    $RUNNER"
echo "SSH:       $SSH_USER@$SSH_HOST:$SSH_PORT"
echo "Max wait:  ${MAX_WAIT}s"
echo "Console:   $CONSOLE_LOG"
echo ""

echo "Starting VM..."
"$RUNNER"

# Wait for QEMU to write its pidfile.
for _ in $(seq 1 10); do
  if [[ -f "$PIDFILE" ]]; then
    break
  fi
  sleep 1
done

if [[ ! -f "$PIDFILE" ]]; then
  echo "ERROR: QEMU did not write pidfile" >&2
  exit 1
fi

# Verify QEMU is listening on the forwarded port.
echo "Checking host port forwarding..."
for _ in $(seq 1 10); do
  if ss -tln 2>/dev/null | grep -q ":$SSH_PORT "; then
    echo "Host port $SSH_PORT is listening."
    break
  fi
  sleep 1
done
if ! ss -tln 2>/dev/null | grep -q ":$SSH_PORT "; then
  echo "WARN: QEMU does not appear to be listening on host port $SSH_PORT" >&2
fi

vm_ssh() {
  # Use sshpass to provide the initial VM password automatically.
  if command -v sshpass >/dev/null 2>&1; then
    sshpass -p "$SSH_PASSWORD" ssh "${SSH_OPTS[@]}" -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" "$@"
  else
    ssh "${SSH_OPTS[@]}" -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" "$@"
  fi
}

echo "Waiting for SSH on $SSH_HOST:$SSH_PORT (up to ${MAX_WAIT}s)..."
elapsed=0
ssh_ready=false
ssh_diag_log="$LOG_DIR/lennert-test-vm-boot-ssh.log"
while [[ "$elapsed" -lt "$MAX_WAIT" ]]; do
  if vm_ssh true >"$ssh_diag_log" 2>&1; then
    ssh_ready=true
    break
  fi
  sleep "$WAIT_INTERVAL"
  elapsed=$((elapsed + WAIT_INTERVAL))
done

if [[ "$ssh_ready" != true ]]; then
  echo "ERROR: SSH not reachable within ${MAX_WAIT}s" >&2
  echo ""
  echo "SSH diagnostics:"
  cat "$ssh_diag_log" 2>/dev/null || true
  echo ""
  echo "Host listeners on port $SSH_PORT:"
  ss -tlnp 2>/dev/null | grep ":$SSH_PORT " || true
  echo ""
  echo "Console log tail:"
  tail -n 100 "$CONSOLE_LOG" 2>/dev/null || true
  fail "SSH readiness"
  exit 1
fi

run_vm_check() {
  local name="$1"
  local cmd="$2"
  echo "Running inside VM: $name"
  local out_log="$LOG_DIR/lennert-test-vm-check-${name// /-}.log"
  if vm_ssh "$cmd" >"$out_log" 2>&1; then
    pass "$name"
  else
    fail "$name"
    echo "  Output:"
    sed 's/^/    /' "$out_log" || true
  fi
}

run_vm_check_allow_exit_codes() {
  local name="$1"
  local cmd="$2"
  local allowed="$3"
  echo "Running inside VM: $name"
  local out_log="$LOG_DIR/lennert-test-vm-check-${name// /-}.log"
  local exit_code=0
  vm_ssh "$cmd" >"$out_log" 2>&1 || exit_code=$?
  if echo " $allowed " | grep -q " $exit_code "; then
    pass "$name"
  else
    fail "$name (exit $exit_code, allowed: $allowed)"
    echo "  Output:"
    sed 's/^/    /' "$out_log" || true
  fi
}

echo "SSH ready after ${elapsed}s"
echo ""

run_vm_check "nixos-version" "nixos-version"
run_vm_check "lennert-system-about" "lennert-system-about"
run_vm_check "lennert-doctor --json" "lennert-doctor --json"
# Inside the VM the hardware scan returns warnings (exit 1), which is a successful scan.
run_vm_check_allow_exit_codes "lennert-hw-scan --json" "lennert-hw-scan --json" "0 1"
run_vm_check "lennert-first-run --dry-run" "lennert-first-run --dry-run | head -20"
run_vm_check "podman --version" "podman --version"
run_vm_check "tailscale --version" "tailscale --version"
run_vm_check "lennert-backup-status" "lennert-backup-status"
run_vm_check "lennert-backup-demo" "lennert-backup-demo"

# Capture a small proof snippet.
echo ""
echo "Proof snippet — nixos-version:"
vm_ssh "nixos-version" 2>/dev/null || true

echo ""
echo "=============================="
echo "Passed: $PASS"
echo "Failed: $FAIL"

if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
exit 0
