#!/bin/bash

#Digimon Story Time Stranger

: ${PREFIX:="./Linux/GamePrefix"}
: ${PROTONPATH:="$HOME/.steam/steam/compatibilitytools.d/GE-Proton10-25"}
: ${GAME_EXE:="./Digimon Story Time Stranger.exe"}

export WINEPREFIX="$PREFIX"
export PROTONPATH
export WINEDLLOVERRIDES="GameOverlayRenderer64,steamclient64,winmm=n,b"
export PROTON_DISABLE_LSTEAMCLIENT=1
export UMU_RUNTIME_UPDATE=0

show_error() {
    local title="$1"
    local message="$2"

    if [ -t 1 ]; then
        echo "=== $title ==="
        echo ""
        echo "$message"
        echo ""
        echo "Press Enter to exit..."
        read
    elif command -v xterm &> /dev/null; then
        xterm -e "echo '=== $title ==='; echo ''; echo '$message'; echo ''; echo 'Press Enter to exit...'; read"
    elif command -v gnome-terminal &> /dev/null; then
        gnome-terminal -- bash -c "echo '=== $title ==='; echo ''; echo '$message'; echo ''; echo 'Press Enter to exit...'; read"
    elif command -v konsole &> /dev/null; then
        konsole -e bash -c "echo '=== $title ==='; echo ''; echo '$message'; echo ''; echo 'Press Enter to exit...'; read"
    elif command -v xfce4-terminal &> /dev/null; then
        xfce4-terminal -e "bash -c \"echo '=== $title ==='; echo ''; echo '$message'; echo ''; echo 'Press Enter to exit...'; read\""
    fi
}

check_filesystem_format() {
    local check_path="$1"
    local device_info
    local filesystem

    local dir_path
    if [ -d "$check_path" ]; then
        dir_path="$check_path"
    else
        dir_path=$(dirname "$check_path")
    fi

    device_info=$(df -T "$dir_path" 2>/dev/null | tail -1)

    if [ -z "$device_info" ]; then
        return 1
    fi

    filesystem=$(echo "$device_info" | awk '{print $2}')

    case "$filesystem" in
        fuseblk|ntfs|exfat|vfat|msdos)
            show_error "Unsupported Filesystem Format" "$(format_filesystem_error "$dir_path" "$filesystem")"
            exit 1
            ;;
    esac

    return 0
}

format_filesystem_error() {
    local file_path="$1"
    local filesystem="$2"

    echo "Unsupported filesystem detected: $filesystem"
    echo ""
    echo "This filesystem type is not supported for running games on Linux/Steam Deck."
    echo ""
    echo "Solution:"
    echo "• Reformat your drive/SD card to a Linux-native filesystem (ext4)"
    echo "• Backup your data first as reformatting will ERASE ALL DATA on the drive"
    echo ""
    echo "After reformatting, reinstall the game and try again."
}

format_game_error() {
    echo "Location: $GAME_EXE"
    echo ""
    echo "Solution:"
    echo "• Make sure the game is installed in the correct location"
    echo "• Verify the file path and permissions"
    echo "• Check if the game installation is complete"
}

format_proton_error() {
    echo "Location: $PROTONPATH"
    echo ""
    echo "Solution:"
    echo "• Make sure Proton-GE is installed in the correct location"
    echo "• Download from: https://github.com/GloriousEggroll/proton-ge-custom"
    echo "• Extract to: ~/.steam/steam/compatibilitytools.d/"
}

if [ -f "$GAME_EXE" ]; then
    check_filesystem_format "$GAME_EXE"
else
    check_filesystem_format "."
fi

if [ ! -f "$GAME_EXE" ]; then
    show_error "Game Executable Not Found" "$(format_game_error)"
    exit 1
fi

if [ ! -d "$PROTONPATH" ]; then
    show_error "Proton Installation Not Found" "$(format_proton_error)"
    exit 1
fi

if command -v umu-run &> /dev/null; then
    umu-run "$GAME_EXE"
else
    ./Linux/UMU/umu-run "$GAME_EXE"
fi
