#!/bin/bash

# Zendesk CLI Helper - Local Installer
# Local testing version that uses files from current directory

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
INSTALL_DIR="$HOME/bin"
COMPLETION_DIR="$HOME/.zsh/completions"
SCRIPT_NAME="zendesk-cli"
LOCAL_MODE=1

# Get version from local script
get_local_version() {
    if [ -f "./zendesk-cli" ]; then
        grep 'ZENDESK_VERSION=' "./zendesk-cli" | head -1 | cut -d'"' -f2 2>/dev/null || echo "dev"
    else
        echo "dev"
    fi
}

# Print colored output
print_status() {
    echo -e "${BLUE}[LOCAL]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    local version=$(get_local_version)
    echo -e "${CYAN}"
    echo "╭─────────────────────────────────────────────────────────────╮"
    echo "│                                                             │"
    echo "│       Zendesk CLI Helper - LOCAL INSTALLER v$version       │"
    echo "│                                                             │"
    echo "╰─────────────────────────────────────────────────────────────╯"
    echo -e "${NC}"
}

# Check if we're in the right directory
check_local_files() {
    print_status "Checking local files..."
    
    if [ ! -f "./zendesk-cli" ]; then
        print_error "zendesk-cli script not found in current directory"
        print_error "Please run this installer from the zendesk-cli project directory"
        exit 1
    fi
    
    if [ ! -f "./completions/_zendesk_cli" ]; then
        print_warning "Completion file not found, will skip completion installation"
    fi
    
    print_success "Local files found"
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    if ! command_exists "zsh"; then
        print_warning "Zsh not found. Completion will be installed but may not work until zsh is installed."
    fi
    
    print_success "Prerequisites check passed"
}

# Create directories
create_directories() {
    print_status "Creating installation directories..."
    
    # Create ~/bin directory
    if [ ! -d "$INSTALL_DIR" ]; then
        mkdir -p "$INSTALL_DIR"
        print_success "Created $INSTALL_DIR"
    else
        print_status "$INSTALL_DIR already exists"
    fi
    
    # Create zsh completions directory
    if [ ! -d "$COMPLETION_DIR" ]; then
        mkdir -p "$COMPLETION_DIR"
        print_success "Created $COMPLETION_DIR"
    else
        print_status "$COMPLETION_DIR already exists"
    fi
}

# Check existing installation
check_existing_installation() {
    local script_path="$INSTALL_DIR/$SCRIPT_NAME"
    
    if [ -f "$script_path" ] && [ -x "$script_path" ]; then
        print_status "Existing installation found"
        
        # Get current installed version
        local current_version=""
        if command_exists "$SCRIPT_NAME"; then
            current_version=$("$SCRIPT_NAME" --version 2>/dev/null | grep 'Version:' | awk '{print $2}' || echo "unknown")
        fi
        
        local local_version=$(get_local_version)
        
        if [ -n "$current_version" ] && [ -n "$local_version" ]; then
            print_status "Current version: v$current_version"
            print_status "Local version: v$local_version"
        fi
        
        if [ "${FORCE_INSTALL:-}" != "1" ]; then
            read -p "Reinstall with local version? (y/N): " -n 1 -r
            echo
            if [[ ! $REPLY =~ ^[Yy]$ ]]; then
                print_status "Installation cancelled"
                exit 0
            fi
        fi
        
        return 0
    else
        print_status "No existing installation found"
        return 1
    fi
}

# Install from local files
install_zendesk_cli() {
    print_status "Installing zendesk-cli script from local files..."
    
    local script_path="$INSTALL_DIR/$SCRIPT_NAME"
    local local_script="./zendesk-cli"
    
    # Verify local script exists and is valid
    if [ ! -f "$local_script" ]; then
        print_error "Local script not found: $local_script"
        return 1
    fi
    
    if [ ! -s "$local_script" ]; then
        print_error "Local script is empty: $local_script"
        return 1
    fi
    
    # Check if it's a valid script
    if ! head -1 "$local_script" | grep -q "#!/usr/bin/env bash"; then
        print_error "Local file doesn't appear to be a valid bash script"
        return 1
    fi
    
    # Create backup of existing file if it exists
    if [ -f "$script_path" ]; then
        cp "$script_path" "${script_path}.backup.$(date +%Y%m%d_%H%M%S)"
        print_status "Created backup of existing installation"
    fi
    
    # Copy to final location and make executable
    cp "$local_script" "$script_path"
    chmod +x "$script_path"
    
    print_success "zendesk-cli installed to $script_path"
}

# Install completion from local files
install_completion() {
    local completion_path="$COMPLETION_DIR/_zendesk_cli"
    local local_completion="./completions/_zendesk_cli"
    
    if [ ! -f "$local_completion" ]; then
        print_warning "Local completion file not found, skipping..."
        return 1
    fi
    
    print_status "Installing zsh completion from local files..."
    
    # Create backup of existing completion if it exists
    if [ -f "$completion_path" ]; then
        cp "$completion_path" "${completion_path}.backup.$(date +%Y%m%d_%H%M%S)"
        print_status "Created backup of existing completion"
    fi
    
    # Copy to final location
    cp "$local_completion" "$completion_path"
    
    print_success "Zsh completion installed to $completion_path"
}

# Check if ~/bin is in PATH
check_path() {
    print_status "Checking PATH configuration..."
    
    if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
        print_warning "$INSTALL_DIR is not in your PATH"
        print_status "To fix this, add the following line to your shell config file:"
        print_status "  ~/.zshrc (for zsh) or ~/.bashrc (for bash):"
        echo ""
        echo -e "${YELLOW}export PATH=\"\$HOME/bin:\$PATH\"${NC}"
        echo ""
        print_status "Then restart your shell or run: source ~/.zshrc"
        return 1
    else
        print_success "$INSTALL_DIR is already in your PATH"
        return 0
    fi
}

# Configure zsh completions
configure_completions() {
    print_status "Configuring zsh completions..."
    
    local zshrc="$HOME/.zshrc"
    local completion_config="fpath=(\$HOME/.zsh/completions \$fpath)"
    local autoload_config="autoload -U compinit && compinit"
    
    if [ -f "$zshrc" ]; then
        # Check if completion path is already configured
        if ! grep -q "fpath=.*\.zsh/completions" "$zshrc"; then
            print_status "Adding completion configuration to ~/.zshrc"
            echo "" >> "$zshrc"
            echo "# Zendesk CLI completion configuration" >> "$zshrc"
            echo "$completion_config" >> "$zshrc"
            echo "$autoload_config" >> "$zshrc"
            print_success "Completion configuration added to ~/.zshrc"
        else
            print_status "Completion configuration already exists in ~/.zshrc"
        fi
    else
        print_warning "~/.zshrc not found. Creating basic configuration..."
        echo "# Zendesk CLI completion configuration" > "$zshrc"
        echo "$completion_config" >> "$zshrc"
        echo "$autoload_config" >> "$zshrc"
        print_success "Created ~/.zshrc with completion configuration"
    fi
}

# Test installation
test_installation() {
    print_status "Testing installation..."
    
    if [ -x "$INSTALL_DIR/$SCRIPT_NAME" ]; then
        if command_exists "$SCRIPT_NAME"; then
            local version=$("$SCRIPT_NAME" --version 2>/dev/null | grep 'Version:' | awk '{print $2}' || echo "unknown")
            print_success "zendesk-cli $version is working correctly"
        else
            print_warning "zendesk-cli installed but not in PATH. You may need to restart your shell."
        fi
    else
        print_error "Installation verification failed"
        return 1
    fi
}

# Main installation function
main() {
    print_header
    
    print_status "Starting LOCAL zendesk-cli installation..."
    local local_version=$(get_local_version)
    print_status "Installing local version: v$local_version"
    echo ""
    
    check_local_files
    check_prerequisites
    create_directories

    # Handle existing installation check
    if check_existing_installation; then
        print_status "Proceeding with local installation/update..."
    else
        print_status "Proceeding with fresh local installation..."
    fi

    install_zendesk_cli
    install_completion
    
    echo ""
    print_status "Local installation completed!"
    echo ""
    
    local path_ok=0
    check_path || path_ok=1
    configure_completions
    
    echo ""
    
    if [ $path_ok -eq 0 ]; then
        test_installation
        echo ""
        print_success "🎉 Local installation successful!"
        print_status "You can now use: zendesk-cli help"
        
        if command_exists "zsh"; then
            print_status "Restart your zsh shell to enable tab completion"
        fi
    else
        print_success "🎉 Local installation completed!"
        print_warning "Please add ~/bin to your PATH and restart your shell"
        print_status "Then run: zendesk-cli help"
    fi
    
    echo ""
    print_status "Testing with local files from: $(pwd)"
}

# Handle script arguments
case "${1:-}" in
    --help|-h)
        echo "Zendesk CLI Helper - Local Installer"
        echo ""
        echo "Usage: $0 [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --help, -h      Show this help message"
        echo "  --force         Force reinstall"
        echo "  --uninstall     Uninstall zendesk-cli"
        echo ""
        echo "Installation locations:"
        echo "  Script: $INSTALL_DIR/$SCRIPT_NAME"
        echo "  Completion: $COMPLETION_DIR/_zendesk_cli"
        echo ""
        echo "NOTE: This installer uses local files from the current directory"
        exit 0
        ;;
    --force)
        FORCE_INSTALL=1
        main
        ;;
    --uninstall)
        print_header
        print_status "Uninstalling zendesk-cli..."
        
        # Remove script
        if [ -f "$INSTALL_DIR/$SCRIPT_NAME" ]; then
            rm "$INSTALL_DIR/$SCRIPT_NAME"
            print_success "Removed $INSTALL_DIR/$SCRIPT_NAME"
        fi
        
        # Remove backups (optional)
        if ls "$INSTALL_DIR/$SCRIPT_NAME.backup."* >/dev/null 2>&1; then
            read -p "Remove backup files too? (y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                rm "$INSTALL_DIR/$SCRIPT_NAME.backup."*
                print_success "Removed backup files"
            fi
        fi
        
        # Remove completion
        if [ -f "$COMPLETION_DIR/_zendesk_cli" ]; then
            rm "$COMPLETION_DIR/_zendesk_cli"
            print_success "Removed $COMPLETION_DIR/_zendesk_cli"
        fi
        
        print_warning "Note: PATH and completion configurations in ~/.zshrc were not removed"
        print_success "Uninstallation completed"
        exit 0
        ;;
    "")
        main
        ;;
    *)
        print_error "Unknown option: $1"
        print_status "Use --help for usage information"
        exit 1
        ;;
esac
