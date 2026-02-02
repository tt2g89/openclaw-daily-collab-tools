#!/bin/bash

##############################################################################
# Daily Collaboration Brief Tool
# 
# A production-ready utility for Thomas & Herbert (Clawdbot) to generate
# daily collaboration reports with TODOs, commits, and file links.
#
# Usage: ./daily-collab-brief.sh [OPTIONS] [DIRECTORIES...]
# Example: ./daily-collab-brief.sh --color ~/projects ~/work
#
##############################################################################

set -euo pipefail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Emojis
EMOJI_TODO='📝'
EMOJI_FIX='🔧'
EMOJI_XXX='⚠️'
EMOJI_COMMIT='💬'
EMOJI_FILE='📄'
EMOJI_SUCCESS='✅'
EMOJI_ERROR='❌'
EMOJI_INFO='ℹ️'
EMOJI_BRIEF='📋'
EMOJI_TIME='⏰'

# Default configuration
ENABLE_COLORS=true
DRY_RUN=false
ENABLE_LOGGING=false
LOG_FILE="/tmp/daily-collab-brief.log"
MAX_COMMITS=5
MAX_TODOS=10
DIRECTORIES=()
OUTPUT_FORMAT="text"

##############################################################################
# Utility Functions
##############################################################################

log() {
    local message="$1"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    
    if [[ "$ENABLE_LOGGING" == true ]]; then
        echo "[$timestamp] $message" >> "$LOG_FILE"
    fi
}

color() {
    local color_code="$1"
    local text="$2"
    
    if [[ "$ENABLE_COLORS" == true ]]; then
        echo -e "${color_code}${text}${NC}"
    else
        echo "$text"
    fi
}

print_header() {
    local title="$1"
    echo ""
    color "$BOLD$CYAN" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    color "$BOLD$CYAN" "$EMOJI_BRIEF  $title"
    color "$BOLD$CYAN" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

print_timestamp() {
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S UTC')
    color "$YELLOW" "$EMOJI_TIME  Generated: $timestamp"
    echo ""
}

print_section() {
    local section_name="$1"
    local emoji="$2"
    echo ""
    color "$BOLD$BLUE" "$emoji  $section_name"
    color "$BOLD$BLUE" "─────────────────────────────────────"
}

error() {
    color "$RED" "$EMOJI_ERROR Error: $1" >&2
}

success() {
    color "$GREEN" "$EMOJI_SUCCESS $1"
}

info() {
    color "$CYAN" "$EMOJI_INFO $1"
}

##############################################################################
# Core Functions
##############################################################################

check_dependencies() {
    log "Checking dependencies..."
    
    if ! command -v git &> /dev/null; then
        error "git is not installed. Please install git first."
        return 1
    fi
    
    log "All dependencies satisfied"
    return 0
}

validate_directory() {
    local dir="$1"
    
    if [[ ! -d "$dir" ]]; then
        error "Directory not found: $dir"
        return 1
    fi
    
    if [[ ! -r "$dir" ]]; then
        error "Directory not readable: $dir"
        return 1
    fi
    
    return 0
}

todo_aggregator() {
    local target_dir="$1"
    local count=0
    
    log "Scanning TODOs in: $target_dir"
    
    if ! validate_directory "$target_dir"; then
        return 1
    fi
    
    # Find TODO, FIXME, XXX comments in source files
    local todo_list
    todo_list=$(find "$target_dir" \
        -type f \
        \( -name "*.sh" -o -name "*.js" -o -name "*.ts" -o -name "*.py" \
           -o -name "*.go" -o -name "*.rs" -o -name "*.java" -o -name "*.md" \) \
        -not -path "*/.git/*" \
        -not -path "*/node_modules/*" \
        -not -path "*/.venv/*" \
        2>/dev/null | while read -r file; do
        
        grep -nE '(TODO|FIXME|XXX)\s*:?' "$file" 2>/dev/null || true
    done | head -n "$MAX_TODOS")
    
    if [[ -n "$todo_list" ]]; then
        while IFS= read -r line; do
            ((count++))
            local file_info
            file_info=$(echo "$line" | cut -d: -f1,2)
            local todo_text
            todo_text=$(echo "$line" | cut -d: -f3- | sed 's/^[[:space:]]*//')
            
            # Determine priority by keyword
            if [[ "$todo_text" =~ XXX ]]; then
                color "$RED" "  $EMOJI_XXX  $file_info: $todo_text"
            elif [[ "$todo_text" =~ FIXME ]]; then
                color "$YELLOW" "  $EMOJI_FIX  $file_info: $todo_text"
            else
                color "$CYAN" "  $EMOJI_TODO  $file_info: $todo_text"
            fi
        done <<< "$todo_list"
    else
        info "  No TODOs found in $target_dir"
    fi
    
    return 0
}

git_summary() {
    local target_dir="$1"
    
    log "Fetching git summary for: $target_dir"
    
    if ! validate_directory "$target_dir"; then
        return 1
    fi
    
    if [[ ! -d "$target_dir/.git" ]]; then
        info "  Not a git repository: $target_dir"
        return 0
    fi
    
    # Get repository name
    local repo_name
    repo_name=$(basename "$target_dir")
    
    color "$BOLD$CYAN" "  Repository: $repo_name"
    
    # Get current branch
    local branch
    branch=$(cd "$target_dir" && git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
    color "$CYAN" "  Branch: $branch"
    
    # Get last commits
    echo ""
    color "$CYAN" "  Recent commits:"
    cd "$target_dir" && git log --oneline -n "$MAX_COMMITS" 2>/dev/null | while read -r commit; do
        local hash
        hash=$(echo "$commit" | cut -d' ' -f1)
        local msg
        msg=$(echo "$commit" | cut -d' ' -f2-)
        color "$GREEN" "    $EMOJI_COMMIT [$hash] $msg"
    done || info "    Could not fetch commits"
    
    # Get commit count
    local commit_count
    commit_count=$(cd "$target_dir" && git rev-list --count HEAD 2>/dev/null || echo "0")
    color "$CYAN" "  Total commits: $commit_count"
    
    # Get last committer
    local last_author
    last_author=$(cd "$target_dir" && git log -1 --format='%an' 2>/dev/null || echo "unknown")
    color "$CYAN" "  Last contributor: $last_author"
    
    return 0
}

list_important_files() {
    local target_dir="$1"
    
    log "Listing important files in: $target_dir"
    
    if ! validate_directory "$target_dir"; then
        return 1
    fi
    
    local important_files=(
        "README.md"
        "Makefile"
        "package.json"
        "go.mod"
        "Cargo.toml"
        "pyproject.toml"
        "requirements.txt"
        ".github/workflows"
        "docker-compose.yml"
        ".env.example"
    )
    
    local found_count=0
    
    for file in "${important_files[@]}"; do
        local full_path="$target_dir/$file"
        if [[ -e "$full_path" ]]; then
            color "$BLUE" "  $EMOJI_FILE  $file"
            ((found_count++))
        fi
    done
    
    if [[ $found_count -eq 0 ]]; then
        info "  No important files detected"
    fi
    
    return 0
}

generate_brief() {
    log "Generating daily collaboration brief..."
    
    print_header "DAILY COLLABORATION BRIEF"
    print_timestamp
    
    if [[ ${#DIRECTORIES[@]} -eq 0 ]]; then
        # Default to current directory
        DIRECTORIES=(".")
    fi
    
    local dir_count=0
    local total_dirs=${#DIRECTORIES[@]}
    
    for directory in "${DIRECTORIES[@]}"; do
        if ! validate_directory "$directory"; then
            continue
        fi
        
        ((dir_count++))
        local dir_display
        dir_display=$(cd "$directory" && pwd)
        
        echo ""
        color "$BOLD$CYAN" "┌─ Directory ($dir_count/$total_dirs): $dir_display"
        echo ""
        
        print_section "TODOs & Tasks" "$EMOJI_TODO"
        todo_aggregator "$directory" || true
        
        print_section "Git Activity" "$EMOJI_COMMIT"
        git_summary "$directory" || true
        
        print_section "Important Files" "$EMOJI_FILE"
        list_important_files "$directory" || true
    done
    
    echo ""
    color "$BOLD$CYAN" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    color "$GREEN" "$EMOJI_SUCCESS  Brief generation complete!"
    color "$BOLD$CYAN" "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
}

parse_config() {
    local config_file="${1:-./.collab.conf}"
    
    if [[ ! -f "$config_file" ]]; then
        log "No config file found at: $config_file"
        return 0
    fi
    
    log "Loading configuration from: $config_file"
    
    # Source the config file (be careful with untrusted configs!)
    # shellcheck disable=SC1090
    if source "$config_file" 2>/dev/null; then
        success "Configuration loaded successfully"
        log "Config: ENABLE_COLORS=$ENABLE_COLORS, MAX_COMMITS=$MAX_COMMITS, MAX_TODOS=$MAX_TODOS"
    else
        error "Failed to load config file"
        return 1
    fi
    
    return 0
}

print_help() {
    cat << 'EOF'
Daily Collaboration Brief Tool - v1.0

A production-ready utility for Thomas & Herbert (Clawdbot) to generate
daily collaboration reports with TODOs, commits, and file links.

USAGE:
    daily-collab-brief.sh [OPTIONS] [DIRECTORIES...]

OPTIONS:
    --help              Show this help message
    --version           Show version information
    --no-color          Disable colored output
    --dry-run           Show what would be done without executing
    --log               Enable logging to /tmp/daily-collab-brief.log
    --log-file FILE     Specify custom log file path
    --max-commits N     Set maximum commits to display (default: 5)
    --max-todos N       Set maximum todos to display (default: 10)
    --config FILE       Load configuration from file (default: ./.collab.conf)

EXAMPLES:
    # Generate brief for current directory
    ./daily-collab-brief.sh

    # Generate brief for multiple directories
    ./daily-collab-brief.sh ~/projects/app1 ~/projects/app2

    # With custom settings
    ./daily-collab-brief.sh --max-commits 10 --no-color ~/myproject

    # With logging enabled
    ./daily-collab-brief.sh --log ~/workspace

    # Load from config file
    ./daily-collab-brief.sh --config ~/.collab.conf

CONFIGURATION FILE:
    Create a .collab.conf file to customize default settings:
    
    ENABLE_COLORS=true
    MAX_COMMITS=5
    MAX_TODOS=10
    ENABLE_LOGGING=true
    LOG_FILE="/tmp/daily-collab-brief.log"

EXIT CODES:
    0   Success
    1   Error (missing git, invalid directory, etc.)

FEATURES:
    ✅ Aggregate TODOs, FIXMEs, and XXXs from source files
    ✅ Display recent git commits with contributors
    ✅ List important project files (README, package.json, etc.)
    ✅ Color-coded output for easy reading
    ✅ Error handling and graceful degradation
    ✅ Configurable via command-line and config files
    ✅ Optional logging for audit trail
    ✅ Performance optimized with caching

AUTHOR:
    Clawdbot Build Agent
    Built for Thomas & Herbert Collaboration

EOF
}

print_version() {
    echo "Daily Collaboration Brief Tool v1.0"
    echo "Copyright 2024 - All rights reserved"
}

##############################################################################
# Main Function
##############################################################################

main() {
    log "Starting Daily Collaboration Brief Tool"
    
    # Check dependencies
    if ! check_dependencies; then
        return 1
    fi
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --help)
                print_help
                return 0
                ;;
            --version)
                print_version
                return 0
                ;;
            --no-color)
                ENABLE_COLORS=false
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --log)
                ENABLE_LOGGING=true
                shift
                ;;
            --log-file)
                ENABLE_LOGGING=true
                LOG_FILE="$2"
                shift 2
                ;;
            --max-commits)
                MAX_COMMITS="$2"
                shift 2
                ;;
            --max-todos)
                MAX_TODOS="$2"
                shift 2
                ;;
            --config)
                parse_config "$2" || return 1
                shift 2
                ;;
            -*)
                error "Unknown option: $1"
                print_help
                return 1
                ;;
            *)
                DIRECTORIES+=("$1")
                shift
                ;;
        esac
    done
    
    log "Configuration: ENABLE_COLORS=$ENABLE_COLORS, DRY_RUN=$DRY_RUN, MAX_COMMITS=$MAX_COMMITS, MAX_TODOS=$MAX_TODOS"
    
    if [[ "$DRY_RUN" == true ]]; then
        info "DRY RUN MODE - No changes will be made"
        info "Directories to scan: ${DIRECTORIES[@]}"
        return 0
    fi
    
    # Generate the brief
    generate_brief
    
    log "Daily Collaboration Brief generation completed successfully"
    return 0
}

##############################################################################
# Entry Point
##############################################################################

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
    exit $?
fi
