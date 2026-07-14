#!/bin/bash
#
# Optimize-MacDisk.sh - A safe, interactive macOS disk cleanup and analysis tool.
#
# The macOS counterpart to Optimize-WindowsDisk.ps1. Same philosophy:
# measure first, clean the safe junk, ANALYZE to find the real space hogs,
# then remove the big stuff yourself with confirmation and a Trash safety net.
#
# It never touches system files (macOS protects those anyway), and anything
# destructive asks you to type a confirmation. Folder deletion goes to the
# Trash (recoverable), not a permanent rm.
#
# Author : Michael Thompson
# License: MIT
# Usage  : chmod +x Optimize-MacDisk.sh && ./Optimize-MacDisk.sh

set -u

# --------------------------------------------------------------- helpers ---

pause() {
    printf "\nPress Enter to return to the menu..."
    read -r _
}

# Human-readable size of a path (works on macOS du)
dir_size() {
    du -sh "$1" 2>/dev/null | awk '{print $1}'
}

# Move a path to the Trash via Finder (recoverable). Falls back to nothing.
move_to_trash() {
    local target="$1"
    osascript -e "tell application \"Finder\" to delete POSIX file \"$target\"" >/dev/null 2>&1
}

# ---------------------------------------------------------------- actions ---

show_free() {
    echo ""
    echo "=== Disk space ==="
    df -h / | awk 'NR==1 || /\/$/'
    echo ""
    echo "Tip: macOS may show 'Purgeable' space (APFS snapshots, caches macOS"
    echo "     can reclaim on demand). Finder's real free number can differ from df."
}

clean_junk() {
    echo ""
    echo "=== Clean junk (user caches, logs, Trash) ==="
    echo "These are rebuildable. This clears CONTENTS only, not the folders."
    echo ""
    echo "  User caches : $(dir_size "$HOME/Library/Caches")   ($HOME/Library/Caches)"
    echo "  User logs   : $(dir_size "$HOME/Library/Logs")   ($HOME/Library/Logs)"
    echo "  Trash       : $(dir_size "$HOME/.Trash")   ($HOME/.Trash)"
    echo ""
    printf "Type YES to clear these: "
    read -r ans
    if [ "$ans" != "YES" ]; then
        echo "Cancelled."
        return
    fi

    # Quit nothing; just clear rebuildable contents. Ignore locked/in-use files.
    echo -n "Clearing user caches... "
    rm -rf "$HOME/Library/Caches/"* 2>/dev/null
    echo "done."

    echo -n "Clearing user logs... "
    rm -rf "$HOME/Library/Logs/"* 2>/dev/null
    echo "done."

    echo -n "Emptying Trash... "
    rm -rf "$HOME/.Trash/"* 2>/dev/null
    echo "done."

    echo ""
    echo "Note: some apps may briefly rebuild caches on next launch."
}

analyze() {
    echo ""
    echo "=== Disk analysis (read-only, deletes nothing) ==="
    echo "Scanning your home folder - this can take a minute..."
    echo ""

    echo "--- Biggest folders in $HOME (top level) ---"
    du -sh "$HOME"/* "$HOME"/Library/* 2>/dev/null | sort -rh | head -n 20

    echo ""
    echo "--- Common Mac space hogs (if present) ---"
    for p in \
        "$HOME/Library/Developer/Xcode/DerivedData" \
        "$HOME/Library/Developer/Xcode/iOS DeviceSupport" \
        "$HOME/Library/Developer/CoreSimulator" \
        "$HOME/Library/Containers/com.docker.docker" \
        "$HOME/Library/Application Support/MobileSync/Backup" \
        "$HOME/Library/Caches" \
        "$HOME/Downloads"
    do
        if [ -e "$p" ]; then
            printf "  %-8s  %s\n" "$(dir_size "$p")" "$p"
        fi
    done

    echo ""
    echo "--- 15 largest individual files under \$HOME ---"
    echo "(searching for files over 300 MB; may take a moment)"
    find "$HOME" -type f -size +300M 2>/dev/null -exec du -h {} + \
        | sort -rh | head -n 15

    echo ""
    echo "Scan complete. Nothing was deleted."
}

delete_folder() {
    echo ""
    echo "=== Delete a folder (moved to Trash, recoverable) ==="
    printf "Enter the FULL path of the folder to delete (or blank to cancel): "
    read -r target
    if [ -z "$target" ]; then
        echo "Cancelled."
        return
    fi
    if [ ! -e "$target" ]; then
        echo "That path does not exist."
        return
    fi

    echo ""
    echo "  Target : $target"
    echo "  Size   : $(dir_size "$target")"
    echo "  It will be moved to the Trash (recoverable until you empty it)."
    echo ""
    printf "Type YES to move this to the Trash: "
    read -r ans
    if [ "$ans" != "YES" ]; then
        echo "Cancelled."
        return
    fi

    move_to_trash "$target"
    if [ -e "$target" ]; then
        echo "Could not move it (permissions or in use). Nothing deleted."
    else
        echo "Moved to Trash. Empty the Trash to finalize the space savings."
    fi
}

show_menu() {
    echo ""
    echo "=============================================="
    echo "        Optimize-MacDisk"
    echo "=============================================="
    df -h / | awk '/\/$/ {print "  Free: " $4 " of " $2 " on /"}'
    echo ""
    echo "  1. Show free space"
    echo "  2. Clean junk (caches, logs, Trash)"
    echo "  3. Analyze disk - find biggest folders & files (read-only)"
    echo "  4. Delete a folder I choose (to Trash)"
    echo "  Q. Quit"
    echo ""
}

# ------------------------------------------------------------------- main ---

while true; do
    show_menu
    printf "Choose an option: "
    read -r choice
    case "$choice" in
        1) show_free; pause ;;
        2) clean_junk; pause ;;
        3) analyze; pause ;;
        4) delete_folder; pause ;;
        q|Q) echo ""; echo "Goodbye."; break ;;
        *) echo "Invalid choice, try again." ;;
    esac
done
