#!/usr/bin/env bash
# NXM Handler Script for Mod Organizer 2 via Proton with auto-learning

NXM_LINK="$1"
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
GAME_FILE="$SCRIPT_DIR/games.list"

PROTON_PATH="$HOME/.steam/steam/steamapps/common/Proton - Experimental/proton"
STEAM_ROOT="$HOME/.steam/steam"

# Ensure game list exists
[[ ! -f "$GAME_FILE" ]] && touch "$GAME_FILE"

FOUND_GAME=false
GAME_KEY=""

# Try to extract the game key from the nxm link
# Example: nxm://skyrimse/mods/123 → GAME_KEY=skyrimse
if [[ "$NXM_LINK" =~ ^nxm://([^/]+)/ ]]; then
    GAME_KEY="${BASH_REMATCH[1]}"
fi

# Search for an existing entry
while IFS='|' read -r FILE_KEY STEAM_APP_ID MO2_PATH; do
    [[ -z "$FILE_KEY" || "$FILE_KEY" =~ ^# ]] && continue
    if [[ "$GAME_KEY" == "$FILE_KEY" ]]; then
        FOUND_GAME=true
        export SteamAppId="$STEAM_APP_ID"
        export STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM_ROOT"
        export STEAM_COMPAT_DATA_PATH="$STEAM_ROOT/steamapps/compatdata/$STEAM_APP_ID"
        "$PROTON_PATH" run "$MO2_PATH" "$NXM_LINK"
        exit 0
    fi
done < "$GAME_FILE"

# If we get here, no match found
if [[ "$FOUND_GAME" = false ]]; then
    # Force open a terminal to ask questions
    if [[ -z "$TERM" ]]; then
        # Try to open a terminal emulator
        exec konsole --noclose -e "$0" "$NXM_LINK"
        exit 0
    fi

    echo "No matching entry for game key: '$GAME_KEY'"
    read -rp "Enter Steam AppID for this game: " NEW_STEAM_ID
    read -rp "Enter full path to nxmhandler.exe for this game: " NEW_MO2_PATH

    # Append to the games list
    echo "${GAME_KEY}|${NEW_STEAM_ID}|${NEW_MO2_PATH}" >> "$GAME_FILE"
    echo "Added entry to $GAME_FILE."

    # Run the game immediately
    export SteamAppId="$NEW_STEAM_ID"
    export STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM_ROOT"
    export STEAM_COMPAT_DATA_PATH="$STEAM_ROOT/steamapps/compatdata/$NEW_STEAM_ID"
    "$PROTON_PATH" run "$NEW_MO2_PATH" "$NXM_LINK"
fi
