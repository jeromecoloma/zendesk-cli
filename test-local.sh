#!/bin/bash

# Local testing script for zendesk-cli
# Tests the script directly without installation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_test() {
    echo -e "${BLUE}[TEST]${NC} $1"
}

print_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
}

print_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "./zendesk-cli" ]; then
    print_fail "zendesk-cli script not found. Run this from the project directory."
    exit 1
fi

print_test "Testing zendesk-cli script directly..."
echo

# Test 1: Script is executable
print_test "Checking if script is executable..."
if [ -x "./zendesk-cli" ]; then
    print_pass "Script is executable"
else
    print_fail "Script is not executable"
    print_test "Making script executable..."
    chmod +x ./zendesk-cli
    print_pass "Script made executable"
fi

# Test 2: Script has valid shebang
print_test "Checking script shebang..."
if head -1 ./zendesk-cli | grep -q "#!/usr/bin/env bash"; then
    print_pass "Valid bash shebang found"
else
    print_fail "Invalid or missing shebang"
fi

# Test 3: Version flag works
print_test "Testing --version flag..."
if ./zendesk-cli --version >/dev/null 2>&1; then
    version_output=$(./zendesk-cli --version 2>&1 | head -1)
    print_pass "Version command works: $version_output"
else
    print_fail "Version command failed"
fi

# Test 4: Help flag works
print_test "Testing --help flag..."
if ./zendesk-cli --help >/dev/null 2>&1; then
    print_pass "Help command works"
else
    print_fail "Help command failed"
fi

# Test 5: Script handles invalid command gracefully
print_test "Testing invalid command handling..."
if ./zendesk-cli invalid-command >/dev/null 2>&1; then
    print_warn "Invalid command didn't return error (may be expected)"
else
    print_pass "Invalid command properly returns error"
fi

# Test 6: Check for required dependencies
print_test "Checking for required dependencies..."
deps_missing=0

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    print_fail "Neither curl nor wget found"
    deps_missing=1
fi

if ! command -v jq >/dev/null 2>&1; then
    print_warn "jq not found (optional, falls back to python3)"
fi

if ! command -v python3 >/dev/null 2>&1; then
    print_warn "python3 not found (needed if jq unavailable)"
fi

if [ $deps_missing -eq 0 ]; then
    print_pass "Required dependencies available"
fi

# Test 7: Config file loading (if exists)
print_test "Testing config file detection..."
if [ -f "./.zendeskrc" ]; then
    print_pass "Local config file found"
elif [ -f "$HOME/.zendeskrc" ]; then
    print_pass "User config file found"
else
    print_warn "No config file found (expected for fresh setup)"
fi

# Test 8: Completion file exists
print_test "Checking completion file..."
if [ -f "./completions/_zendesk_cli" ]; then
    print_pass "Completion file exists"
else
    print_fail "Completion file missing"
fi

echo
print_test "Basic tests completed!"
echo

# Test with symlink simulation
print_test "Testing with symlink (simulates installation)..."
if [ -L "./zendesk-cli-test" ]; then
    rm ./zendesk-cli-test
fi

ln -s ./zendesk-cli ./zendesk-cli-test
if ./zendesk-cli-test --version >/dev/null 2>&1; then
    print_pass "Symlink test passed"
else
    print_fail "Symlink test failed"
fi
rm ./zendesk-cli-test

echo
echo -e "${BLUE}=== Testing Summary ===${NC}"
echo "✅ Run './zendesk-cli --help' to test manually"
echo "✅ Run './install-local.sh' to test local installation"
echo "✅ Run './install-local.sh --uninstall' to clean up"
echo

# Quick manual test suggestions
echo -e "${BLUE}=== Manual Test Suggestions ===${NC}"
echo "1. Test help: ./zendesk-cli --help"
echo "2. Test version: ./zendesk-cli --version"  
echo "3. Test invalid command: ./zendesk-cli badcommand"
echo "4. Test with debug: ZENDESK_DEBUG=1 ./zendesk-cli list-workspaces"
echo "5. Install locally: ./install-local.sh"
echo "6. Test installed version: zendesk-cli --help"
echo "7. Uninstall: ./install-local.sh --uninstall"