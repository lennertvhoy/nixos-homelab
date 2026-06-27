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
for target in switch install-baremetal format-disk; do
  output=$(make "$target" 2>&1 || true)
  if echo "$output" | grep -q "ERROR: This target is guarded"; then
    pass "make $target refuses by default"
  else
    fail "make $target did not refuse by default"
  fi
done

# Approval file does not make dangerous targets destructive.
if [[ ! -f .human-approved-baremetal ]]; then
  touch .human-approved-baremetal
  output=$(make switch 2>&1 || true)
  if echo "$output" | grep -q "does NOT run 'nixos-rebuild switch'"; then
    pass "make switch only prints next steps even with approval file"
  else
    fail "make switch behaved unexpectedly with approval file"
  fi
  rm -f .human-approved-baremetal
else
  fail ".human-approved-baremetal already exists; guardrail test skipped"
fi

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
  if "scripts/bin/$cmd" --json >/dev/null 2>&1; then
    pass "$cmd --json works"
  else
    fail "$cmd --json failed"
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

# StateDD hygiene check.
echo ""
echo "Checking StateDD hygiene..."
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
