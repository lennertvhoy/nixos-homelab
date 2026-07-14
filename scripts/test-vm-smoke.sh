#!/usr/bin/env bash
set -euo pipefail

# test-vm-smoke.sh — host-side VM smoke test foundation.
# This script is intentionally bounded: it does not boot the VM by default.
# It validates launch scripts, Makefile guardrails, and the command suite.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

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

echo "VM smoke test foundation"
echo "========================="
echo "Repo: $REPO_ROOT"
echo ""

# Launch scripts exist and are executable.
echo "Checking launch scripts..."
for script in scripts/run-vm-desktop.sh scripts/run-vm-nested.sh scripts/run-vm-ssh.sh scripts/run-vm-headless.sh; do
  if [[ -x "$script" ]]; then
    pass "$script exists and is executable"
  else
    fail "$script missing or not executable"
  fi
done

# Makefile guardrails refuse by default.
echo ""
echo "Checking Makefile guardrails..."
for target in switch install-baremetal; do
  output=$(make "$target" 2>&1 || true)
  if echo "$output" | grep -q "ERROR: This action is guarded"; then
    pass "make $target refuses by default"
  else
    fail "make $target did not refuse by default"
  fi
done

# format-disk refuses without an explicit disk.
output=$(make format-disk 2>&1 || true)
if echo "$output" | grep -q "format-disk requires an explicit disk"; then
  pass "make format-disk refuses without DISK="
else
  fail "make format-disk did not refuse without DISK="
fi

# format-disk refuses by default when DISK is explicit.
output=$(make format-disk DISK=/dev/nvme0n1 2>&1 || true)
if echo "$output" | grep -q "ERROR: This action is guarded"; then
  pass "make format-disk DISK=... refuses by default"
else
  fail "make format-disk DISK=... did not refuse by default"
fi

# Approval file does not make dangerous targets destructive.
mkdir -p .local-approvals
rm -f .local-approvals/switch-ff-nixos-replica-vm.yaml
cat > .local-approvals/switch-ff-nixos-replica-vm.yaml <<'EOF'
action: switch
host: ff-nixos-replica-vm
created: 2026-06-27T18:00:00+00:00
expires: 2099-06-27T19:00:00+00:00
confirmation_phrase: I_APPROVE
reason: smoke test approval
EOF
output=$(make switch 2>&1 || true)
if echo "$output" | grep -q "does NOT run 'nixos-rebuild switch'"; then
  pass "make switch only prints next steps even with approval file"
else
  fail "make switch behaved unexpectedly with approval file"
fi
rm -f .local-approvals/switch-ff-nixos-replica-vm.yaml
rmdir .local-approvals 2>/dev/null || true

# Command suite exists and produces output.
echo ""
echo "Checking command suite..."
for cmd in lennert-system-about lennert-doctor lennert-hw-scan lennert-first-run; do
  if [[ -x "scripts/bin/$cmd" ]]; then
    pass "scripts/bin/$cmd exists and is executable"
  else
    fail "scripts/bin/$cmd missing or not executable"
  fi

done

# Persistent libvirt VM scripts exist and are executable.
echo ""
echo "Checking persistent libvirt VM scripts..."
for script in scripts/vm-persistent-create.sh scripts/vm-persistent-start.sh scripts/vm-persistent-stop.sh scripts/vm-persistent-rebuild.sh scripts/vm-persistent-delete.sh scripts/vm-persistent-status.sh scripts/vm-persistent-common.sh; do
  if [[ -x "$script" ]]; then
    pass "$script exists and is executable"
  else
    fail "$script missing or not executable"
  fi
done

for target in vm-persistent-create vm-persistent-start vm-persistent-stop vm-persistent-rebuild vm-persistent-delete vm-persistent-status; do
  if make -n "$target" >/dev/null 2>&1; then
    pass "make $target is defined"
  else
    fail "make $target is not defined"
  fi
done

for cmd in lennert-system-about lennert-doctor lennert-hw-scan; do
  if "scripts/bin/$cmd" --help >/dev/null 2>&1; then
    pass "$cmd --help works"
  else
    fail "$cmd --help failed"
  fi

  # lennert-hw-scan may exit 1 when it finds warnings; that is intentional.
  if [[ "$cmd" == "lennert-hw-scan" ]]; then
    hw_json_exit=0
    hw_json_output=$("scripts/bin/$cmd" --json 2>/dev/null) || hw_json_exit=$?
    if [[ "$hw_json_exit" -eq 0 || "$hw_json_exit" -eq 1 ]]; then
      pass "$cmd --json works (exit $hw_json_exit)"
    else
      fail "$cmd --json failed unexpectedly (exit $hw_json_exit)"
    fi
    if echo "$hw_json_output" | python3 -c 'import sys,json; d=json.load(sys.stdin); assert "schema_version" in d; assert "scan_verdict" in d; assert "blockers" in d; assert "warnings" in d; assert "risk_notes" in d; assert "cpu" in d; assert "host" in d; print("structure ok")' >/dev/null 2>&1; then
      pass "$cmd --json has required hardware scan fields"
    else
      fail "$cmd --json missing required hardware scan fields"
    fi

    hw_text_exit=0
    "scripts/bin/$cmd" >/dev/null 2>&1 || hw_text_exit=$?
    if [[ "$hw_text_exit" -eq 0 || "$hw_text_exit" -eq 1 ]]; then
      pass "$cmd text mode works (exit $hw_text_exit)"
    else
      fail "$cmd text mode failed unexpectedly (exit $hw_text_exit)"
    fi
  else
    if "scripts/bin/$cmd" --json >/dev/null 2>&1; then
      pass "$cmd --json works"
    else
      fail "$cmd --json failed"
    fi
  fi

  # Validate JSON structure for doctor.
  if [[ "$cmd" == "lennert-doctor" ]]; then
    if "scripts/bin/$cmd" --json | python3 -c 'import sys,json; d=json.load(sys.stdin); assert "product" in d; assert "overall" in d; assert "vm_mode" in d; assert "release_readiness" in d; assert "verdict" in d["release_readiness"]; assert "blockers" in d["release_readiness"]; assert "warnings" in d["release_readiness"]; assert "checks" in d; assert len(d["checks"]) > 0; print("structure ok")' >/dev/null 2>&1; then
      pass "$cmd --json has required release_readiness fields"
    else
      fail "$cmd --json missing required release_readiness fields"
    fi
  fi
done

if scripts/bin/lennert-first-run --dry-run >/dev/null 2>&1; then
  pass "lennert-first-run --dry-run works"
else
  fail "lennert-first-run --dry-run failed"
fi

# Guard action tests.
echo ""
echo "Checking guard action tests..."
if python3 scripts/test_guard_action.py >/dev/null 2>&1; then
  pass "scripts/test_guard_action.py"
else
  fail "scripts/test_guard_action.py"
fi

# Migration readiness tests.
echo ""
echo "Checking migration readiness tests..."
if python3 scripts/test_migration_readiness.py >/dev/null 2>&1; then
  pass "scripts/test_migration_readiness.py"
else
  fail "scripts/test_migration_readiness.py"
fi

# Hardware scanner unit tests.
echo ""
echo "Checking hardware scanner tests..."
if python3 scripts/test_hw_scan.py >/dev/null 2>&1; then
  pass "scripts/test_hw_scan.py"
else
  fail "scripts/test_hw_scan.py"
fi

# StateSpec hygiene check.
echo ""
echo "Checking StateSpec hygiene..."
if python3 scripts/check_state_docs.py --bootstrap-gate >/dev/null 2>&1; then
  pass "check_state_docs.py --bootstrap-gate"
else
  fail "check_state_docs.py --bootstrap-gate"
fi

# Optional: flake check (can be slow, so it runs only if nix is available).
echo ""
echo "Checking flake evaluation..."
if command -v nix >/dev/null 2>&1; then
  if nix flake check --no-build . >/dev/null 2>&1; then
    pass "nix flake check --no-build"
  else
    fail "nix flake check --no-build"
  fi
else
  pass "nix not available; flake check skipped"
fi

# Summary.
echo ""
echo "=============================="
echo "Passed: $PASS"
echo "Failed: $FAIL"

if [[ "$FAIL" -gt 0 ]]; then
  exit 1
fi
exit 0
