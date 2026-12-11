#!/usr/bin/env bash
#
# Dotfiles symlink manager
#
# Usage:
#   ./install.sh                       Install everything
#   ./install.sh .config/i3 .xprofile  Install selected paths
#   ./install.sh -r                    Remove all installed symlinks
#   ./install.sh -r .config/i3         Remove selected symlinks
#   ./install.sh -n                    Dry run installation
#   ./install.sh -r -n                 Dry run removal
#   ./install.sh -h                    Show help
#
# Existing files are backed up to:
#   ~/.dotfiles-backup/<timestamp>/
#
# Only symlinks pointing into this repository are removed.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO/home"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

dry=0
mode=install
prefixes=()
backup_needed=0

# Collected for the grouped summary printed at the end of each run.
backed_up=()
linked=()
removed=()
removed_dangling=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [PREFIX...]

Manage dotfiles symlinks.

Modes:
  (default)           Install symlinks
  -r, --remove        Remove installed symlinks

Options:
  -n, --dry-run       Show what would happen without making changes
  -h, --help          Show this help message

Arguments:
  PREFIX              Only process paths starting with this prefix.
                      Multiple prefixes are supported.

Examples:
  ./install.sh
  ./install.sh .config/i3 .xprofile
  ./install.sh -r
  ./install.sh -r .config/i3
  ./install.sh -n
  ./install.sh -r -n .config/i3

Backups:
  Existing files are moved to:
  ~/.dotfiles-backup/<timestamp>/

Only symlinks pointing into this repository are removed.
EOF
}

# Parse arguments.
while (($#)); do
    case "$1" in
        -r|--remove)
            mode=remove
            ;;
        -n|--dry-run)
            dry=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            prefixes+=("$@")
            break
            ;;
        -*)
            echo "Unknown option: $1" >&2
            echo "Use -h for help." >&2
            exit 1
            ;;
        *)
            prefixes+=("$1")
            ;;
    esac
    shift
done

run() {
    if ((dry)); then
        echo "  $*"
    else
        "$@"
    fi
}

wanted() {
    ((${#prefixes[@]})) || return 0

    local p
    for p in "${prefixes[@]}"; do
        [[ $1 == "$p"* ]] && return 0
    done

    return 1
}

# Check whether a symlink points into our source directory.
is_our_link() {
    local target
    target="$(readlink -m "$1")"
    [[ $target == "$SRC"/* ]]
}

# Create a backup of an existing destination.
backup_file() {
    local dest="$1"
    local rel="$2"

    run mkdir -p "$BACKUP/$(dirname "$rel")"
    run mv "$dest" "$BACKUP/$rel"

    backup_needed=1
    backed_up+=("$rel")
}

# Print one group of the summary, skipping empty groups.
print_group() {
    local title="$1"
    shift

    (($#)) || return 0

    echo "$title:"
    printf '  %s\n' "$@"
    echo
}

# Remove installed symlinks.
remove_links() {
    local link rel

    echo "Removing dotfiles symlinks..."

    while IFS= read -r -d '' link; do
        is_our_link "$link" || continue

        rel="${link#"$HOME"/}"
        wanted "$rel" || continue

        run rm "$link"
        removed+=("$rel")

    done < <(find "$HOME" -type l -print0)

    echo "Done."
    echo
    print_group "Removed" "${removed[@]}"
}

# Install symlinks.
install_links() {
    local file rel dest

    echo "Installing dotfiles..."

    while IFS= read -r -d '' file; do
        rel="${file#"$SRC"/}"
        wanted "$rel" || continue

        dest="$HOME/$rel"

        if [[ -L $dest ]]; then
            if [[ $(readlink -f "$dest" 2>/dev/null || true) == "$file" ]]; then
                continue
            fi

            if is_our_link "$dest"; then
                run rm "$dest"
            else
                backup_file "$dest" "$rel"
            fi

        elif [[ -e $dest ]]; then
            backup_file "$dest" "$rel"
        fi

        run mkdir -p "$(dirname "$dest")"
        run ln -s "$file" "$dest"

        linked+=("$rel")

    done < <(find "$SRC" -type f -print0 | sort -z)

    # Remove dangling symlinks pointing into this repository.
    local dir depth link

    for dir in "$HOME" "$HOME/.config" "$HOME/.local" "$HOME/.emacs.d"; do
        [[ -d $dir ]] || continue

        depth=(-maxdepth 1)
        [[ $dir == "$HOME" ]] || depth=()

        while IFS= read -r -d '' link; do
            [[ ! -e $link ]] || continue
            is_our_link "$link" || continue

            rel="${link#"$HOME"/}"
            wanted "$rel" || continue

            run rm "$link"
            removed_dangling+=("$rel")

        done < <(find "$dir" "${depth[@]}" -type l -print0 2>/dev/null)
    done

    echo "Done."
    echo
    print_group "Backed up" "${backed_up[@]}"
    print_group "Linked" "${linked[@]}"
    print_group "Removed dangling" "${removed_dangling[@]}"
}

case "$mode" in
    install)
        install_links
        ;;
    remove)
        remove_links
        ;;
esac

# Print backup location if any files were backed up.
if ((backup_needed)); then
    echo "Backup directory:"
    echo "  $BACKUP"
    echo
    echo "You can safely remove it when no longer needed:"
    echo "  rm -rf '$BACKUP'"
fi
