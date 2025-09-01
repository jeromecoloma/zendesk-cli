# Local Testing Guide

This guide explains how to test zendesk-cli locally before pushing changes to GitHub.

## Quick Start

```bash
# Run automated tests
./test-local.sh

# Test local installation
./install-local.sh

# Clean up after testing
./install-local.sh --uninstall
```

## Testing Methods

### 1. Direct Testing (Method 2)

Test the script directly without installation:

```bash
# Basic functionality tests
./zendesk-cli --help
./zendesk-cli --version

# Test with environment variables
ZENDESK_DEBUG=1 ./zendesk-cli list-tickets

# Test error handling
./zendesk-cli invalid-command
```

**Pros:** Quick feedback, no installation needed
**Cons:** Doesn't test installation process

### 2. Local Installation Testing (Method 1)

Test the complete installation process using local files:

```bash
# Install from local files
./install-local.sh

# Test installed version
zendesk-cli --help
zendesk-cli --version

# Test tab completion (restart shell first)
zendesk-cli <TAB>

# Uninstall when done
./install-local.sh --uninstall
```

**Pros:** Tests complete installation flow, tests PATH setup, tests completions
**Cons:** Modifies your system (~/bin, ~/.zshrc)

## Test Scenarios

### Pre-Push Checklist

- [ ] `./test-local.sh` passes all tests
- [ ] `./zendesk-cli --help` shows correct usage
- [ ] `./zendesk-cli --version` shows correct version
- [ ] `./install-local.sh` installs successfully  
- [ ] Installed `zendesk-cli --help` works
- [ ] Tab completion works (if using zsh)
- [ ] `./install-local.sh --uninstall` cleans up properly

### Feature Testing

When adding new features:

```bash
# Test new command directly
./zendesk-cli new-command

# Test with different config scenarios
echo 'ZENDESK_SUBDOMAIN="test"' > .zendeskrc
echo 'ZENDESK_EMAIL="test@example.com"' >> .zendeskrc
echo 'ZENDESK_API_TOKEN="test_token"' >> .zendeskrc
./zendesk-cli new-command

# Test error cases
./zendesk-cli new-command invalid-args

# Clean up test config
rm .zendeskrc
```

### Installation Testing

Test different installation scenarios:

```bash
# Fresh install
./install-local.sh

# Update install (when already installed)
./install-local.sh

# Force reinstall
./install-local.sh --force

# Clean uninstall
./install-local.sh --uninstall
```

## Test Files

- `test-local.sh` - Automated test suite
- `install-local.sh` - Local version of installer
- `.zendeskrc.test` - Test configuration file (create as needed)

## Debugging

### Enable Debug Mode

```bash
ZENDESK_DEBUG=1 ./zendesk-cli command
```

### Check Config Loading

```bash
# Test with different config locations
echo 'ZENDESK_DEBUG=1' > ./.zendeskrc
./zendesk-cli list-tickets

# Clean up
rm ./.zendeskrc
```

### Test with Minimal Environment

```bash
# Test without any config
env -i PATH="$PATH" ./zendesk-cli --help
```

## Common Issues

### Script Not Executable
```bash
chmod +x ./zendesk-cli
```

### Missing Dependencies
```bash
# Check for curl/wget
command -v curl || command -v wget

# Check for jq (optional)
command -v jq

# Check for python3 (fallback)
command -v python3
```

### PATH Issues (After Local Install)
```bash
# Check if ~/bin is in PATH
echo $PATH | grep -q "$HOME/bin" && echo "✅ ~/bin in PATH" || echo "❌ ~/bin not in PATH"

# Add to PATH if missing
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

## Integration with Git Workflow

### Before Committing
```bash
# Run full test suite
./test-local.sh

# Test installation
./install-local.sh
zendesk-cli --help
./install-local.sh --uninstall
```

### Before Pushing
```bash
# Final verification
./test-local.sh
echo "✅ Ready to push!"
```

### Testing Different Versions
```bash
# Test current version
./zendesk-cli --version

# Update version in script
sed -i 's/ZENDESK_VERSION="[^"]*"/ZENDESK_VERSION="1.1.0"/' zendesk-cli

# Test updated version
./zendesk-cli --version
```

## Notes

- Local installer modifies `~/bin/zendesk-cli` and `~/.zsh/completions/_zendesk_cli`
- Always run `./install-local.sh --uninstall` to clean up after testing
- The local installer creates backups of existing files
- Test completion requires restarting your shell or running `exec zsh`