#!/usr/bin/env bash
set -euo pipefail

BIN="${1:-./build/cfg2toml.exe}"
if [ -f "${BIN}.exe" ] && [ ! -f "$BIN" ]; then
    BIN="${BIN}.exe"
fi
case "$BIN" in
    /* | ./* | ../*) ;;
    *) BIN="./$BIN" ;;
esac

pass=0
fail=0

run_expect_ok() {
    local name="$1"
    local input="$2"
    local expected="$3"
    local out rc

    set +e
    out="$(printf '%s\n' "$input" | "$BIN" 2>/dev/null)"
    rc=$?
    set -e

    if [ "$rc" -eq 0 ] && { { [ -z "$expected" ] && [ -z "$out" ]; } || { [ -n "$expected" ] && printf '%s\n' "$out" | grep -Fq "$expected"; }; }; then
        echo "[PASS] $name"
        pass=$((pass + 1))
    else
        echo "[FAIL] $name: rc=$rc, expected '$expected', got: $out"
        fail=$((fail + 1))
    fi
}

run_expect_fail() {
    local name="$1"
    local input="$2"
    local rc

    set +e
    printf '%s\n' "$input" | "$BIN" >/dev/null 2>&1
    rc=$?
    set -e

    if [ "$rc" -ne 0 ]; then
        echo "[PASS] $name"
        pass=$((pass + 1))
    else
        echo "[FAIL] $name: expected non-zero exit code, got 0"
        fail=$((fail + 1))
    fi
}

run_expect_ok "empty input" "" ""
run_expect_ok "scientific number" "freq is 2.4e9;" "freq = 2400000000.0"
run_expect_ok "nested arrays and expressions" \
    "base_val is 1.6e1; grid is (list 1.0e0 \$<?[base_val - 1.0e1]\$> (list 9.0e0 \$<?[sqrt(1.6e1 + 9.0e0)]\$>) );" \
    "grid = [1.0, 6.0, [9.0, 5.0]]"
run_expect_ok "add sub sqrt" \
    "a is 2.5e1; b is 1.0e1; res is \$<?[a + b - sqrt(1.0e2)]\$>;" \
    "res = 25.0"

run_expect_fail "negative sqrt" "x is \$<?[sqrt(-4.0e0)]\$>;"
run_expect_fail "unknown constant" "x is \$<?[missing_var + 1.0e0]\$>;"
run_expect_fail "uppercase identifier rejected" "BadName is 1.0e0;"
run_expect_fail "unterminated array rejected" "arr is (list 1.0e0 2.0e0;"

echo "Passed: $pass, Failed: $fail"
[ "$fail" -eq 0 ]
