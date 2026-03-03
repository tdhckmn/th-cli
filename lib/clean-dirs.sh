#!/usr/bin/env bash
# clean-dirs: sweep Desktop, Downloads, Movies, Screenshots (trash or hard delete)
# Called by th clean-dirs [--old] [--lotr|--harry|--cinderella] [--hard] [--quiet]

clean_dirs_main() {
  local DIRS=("$HOME/Desktop" "$HOME/Movies" "$HOME/Downloads" "$HOME/Screenshots")
  local total_cleaned=0
  local AGE_LIMIT="+15"
  local ONLY_OLD_SCROLLS=false
  local THEME="default"
  local HARD_DELETE=false
  local QUIET_MODE=false

  for arg in "$@"; do
    case "$arg" in
      --old) ONLY_OLD_SCROLLS=true ;;
      --cinderella) THEME="cinderella" ;;
      --lotr) THEME="lotr" ;;
      --harry) THEME="harry" ;;
      --hard) HARD_DELETE=true ;;
      --quiet) QUIET_MODE=true; HARD_DELETE=true ;;
    esac
  done

  set_theme() {
    case "$1" in
      cinderella)
        MSG_OLD_MODE="📜 Summoning only scrolls older than 15 days... 🕰️"
        MSG_HARD_DELETE_WARNING="🚨 By royal decree, you have chosen to turn items to dust! This is permanent. Without this decree, they would only be sent to the royal trash. 🚨"
        MSG_WELCOME="✨🕰️ Welcome, Cinderella! Your enchanted housecleaning begins... 🧹👑"
        MSG_ENTERING_DIR="🏰 Entering the chamber: %s\n"
        MSG_NO_FILES="🧼 No files in need of royal attention here! Moving on... ✨"
        MSG_FILES_FOUND="📜 Discovered %d file(s):\n"
        MSG_FILE_ITEM="   🧺"
        MSG_CONFIRM="🧚 Shall I wave my wand and send these to the royal trash bin? (y/n): "
        MSG_CONFIRM_HARD="TURN BACK! Are you sure you want to turn these to dust forever? This can't be undone! (y/n): "
        MSG_CLEANING="🪄✨ Bibbidi-bobbidi-boo! Cleaning in progress..."
        MSG_CLEANED_COUNT="✅ %d item(s) have been whisked away to the royal Trash! 🗑️\n"
        MSG_CLEANED_COUNT_HARD="✅ %d item(s) have been permanently turned into dust! ✨\n"
        MSG_SKIPPING="❌ Very well, Princess. These treasures may remain... for now."
        MSG_DIR_NOT_FOUND="❓ The chamber %s seems to have vanished into the mist... 🏞️\n"
        MSG_COMPLETE="👑✨ Cleanup complete, Cinderella!"
        MSG_TOTAL_CLEANED="🧮 Total enchanted items cleaned: %d\n"
        MSG_GOODBYE="🎉 May your files live happily ever after... 💫"
        ;;
      lotr)
        MSG_OLD_MODE="📜 Seeking only the ancient artifacts, older than 15 days... 🏔️"
        MSG_HARD_DELETE_WARNING="⚔️ You have chosen the path of destruction! Items will be cast into the fires of Mount Doom, lost forever. Otherwise, they would merely be banished to the Dead Marshes. ⚔️"
        MSG_WELCOME="⚔️ The Fellowship of the Clean is assembled! Our quest begins... 🌋"
        MSG_ENTERING_DIR="🗺️ Venturing into the realm of: %s\n"
        MSG_NO_FILES="✨ Nothing to purge in this land. Onward! 💨"
        MSG_FILES_FOUND="🔍 We have found %d item(s):\n"
        MSG_FILE_ITEM="   ⚜️"
        MSG_CONFIRM="💍 Shall we cast these into the fires of Mount Doom? (y/n): "
        MSG_CONFIRM_HARD="🔥 Are you sure? To cast them into the fire is to destroy them forever! (y/n): "
        MSG_CLEANING="🔥 For Frodo! The items are being unmade..."
        MSG_CLEANED_COUNT="✅ %d artifact(s) have been destroyed! 🔥\n"
        MSG_CLEANED_COUNT_HARD="✅ %d artifact(s) have been permanently destroyed! 🔥\n"
        MSG_SKIPPING="❌ You shall not pass! These items are spared... for now."
        MSG_DIR_NOT_FOUND="❓ The path to %s is hidden from us... 🌫️\n"
        MSG_COMPLETE="👑✨ The quest is complete! Middle-earth is clean."
        MSG_TOTAL_CLEANED="📜 Total artifacts cleansed: %d\n"
        MSG_GOODBYE="🎉 Until our next adventure... Hobbit high-five! ✋"
        ;;
      harry)
        MSG_OLD_MODE="📜 Using the Time-Turner to find items older than 15 days... ⏳"
        MSG_HARD_DELETE_WARNING="☠️ You are about to use an Unforgivable Curse! Items will be destroyed permanently. Normally, they would just be sent to the Room of Hidden Things. ☠️"
        MSG_WELCOME="🦉 An owl has arrived! Your magical cleanup of Muggle artifacts begins... 🧹✨"
        MSG_ENTERING_DIR="⚡ Entering the chamber: %s\n"
        MSG_NO_FILES="✨ Mischief managed! No files need vanishing here. ✨"
        MSG_FILES_FOUND="📜 We've discovered %d item(s) on the Marauder's Map:\n"
        MSG_FILE_ITEM="   - 🧙"
        MSG_CONFIRM="🪄 Shall we cast 'Evanesco' and make these disappear? (y/n): "
        MSG_CONFIRM_HARD="☠️ Are you sure you want to cast the Killing Curse? There is no counter-curse! (y/n): "
        MSG_CLEANING="🧹 Wingardium Leviosa! Cleaning in progress..."
        MSG_CLEANED_COUNT="✅ %d item(s) have vanished into the Room of Requirement! 🚪\n"
        MSG_CLEANED_COUNT_HARD="✅ %d item(s) have been permanently destroyed with 'Avada Kedavra'! 💀\n"
        MSG_SKIPPING="❌ Very well. We shall leave these be... for now."
        MSG_DIR_NOT_FOUND="❓ The chamber %s must be protected by a Muggle-Repelling Charm... 🌫️\n"
        MSG_COMPLETE="👑✨ Magical cleanup complete!"
        MSG_TOTAL_CLEANED="📜 Total items vanished: %d\n"
        MSG_GOODBYE="🎉 All was well. 💫"
        ;;
      *)
        MSG_OLD_MODE="Searching for files older than 15 days"
        MSG_HARD_DELETE_WARNING="WARNING: You have selected permanent deletion. Files will be erased forever. By default, files are moved to the trash."
        MSG_WELCOME="Starting cleanup"
        MSG_ENTERING_DIR="Entering directory: %s\n"
        MSG_NO_FILES="No files to clean in this directory."
        MSG_FILES_FOUND="Found %d file(s):\n"
        MSG_FILE_ITEM="   -"
        MSG_CONFIRM="Move these files to trash? (y/n): "
        MSG_CONFIRM_HARD="Permanently delete these files? This action cannot be undone. (y/n): "
        MSG_CLEANING="Moving files to trash..."
        MSG_CLEANED_COUNT="%d item(s) moved to trash.\n"
        MSG_CLEANED_COUNT_HARD="%d item(s) permanently deleted.\n"
        MSG_SKIPPING="Skipping cleanup for this directory."
        MSG_DIR_NOT_FOUND="Directory %s not found.\n"
        MSG_COMPLETE="Cleanup complete."
        MSG_TOTAL_CLEANED="Total items cleaned: %d\n"
        MSG_GOODBYE="Done."
        ;;
    esac
  }

  set_theme "$THEME"

  if $QUIET_MODE; then
    exec 3>&1
    exec 4>&2
    exec >/dev/null 2>&1
  fi

  move_to_trash() {
    local count=0 f
    for f in "$@"; do
      if [ -e "$f" ]; then
        osascript -e "tell application \"Finder\" to delete POSIX file \"${f}\"" >/dev/null 2>&1
        ((count++)) || true
      fi
    done
    echo "$count"
  }

  hard_delete() {
    local count=0 f
    for f in "$@"; do
      if [ -e "$f" ]; then
        rm "$f"
        ((count++)) || true
      fi
    done
    echo "$count"
  }

  if $HARD_DELETE; then
    echo "$MSG_HARD_DELETE_WARNING"
    echo
  fi

  if $ONLY_OLD_SCROLLS; then
    echo "$MSG_OLD_MODE"
    echo
  fi

  echo "$MSG_WELCOME"
  echo

  local dir files file confirm confirm_msg cleaned_msg cleaned
  for dir in "${DIRS[@]}"; do
    if [ -d "$dir" ]; then
      printf "$MSG_ENTERING_DIR" "$dir"

      if $ONLY_OLD_SCROLLS; then
        files=()
        while IFS= read -r -d '' file; do files+=("$file"); done < <(find "$dir" -type f -mtime "$AGE_LIMIT" -print0 2>/dev/null) || true
      else
        files=()
        while IFS= read -r -d '' file; do files+=("$file"); done < <(find "$dir" -type f -print0 2>/dev/null) || true
      fi

      if [ ${#files[@]} -eq 0 ]; then
        echo "$MSG_NO_FILES"
        echo
        continue
      fi

      printf "$MSG_FILES_FOUND" "${#files[@]}"
      for file in "${files[@]}"; do
        echo "$MSG_FILE_ITEM $(basename "$file")"
      done

      echo
      confirm_msg="$MSG_CONFIRM"
      cleaned_msg="$MSG_CLEANED_COUNT"
      if $HARD_DELETE; then
        confirm_msg="$MSG_CONFIRM_HARD"
        cleaned_msg="$MSG_CLEANED_COUNT_HARD"
      fi

      if $QUIET_MODE; then
        confirm="y"
      else
        read -p "$confirm_msg" confirm
      fi

      if [[ "$confirm" == "y" ]]; then
        echo "$MSG_CLEANING"
        if $HARD_DELETE; then
          cleaned=$(hard_delete "${files[@]}")
        else
          cleaned=$(move_to_trash "${files[@]}")
        fi
        printf "$cleaned_msg" "$cleaned"
        total_cleaned=$((total_cleaned + cleaned))
      else
        echo "$MSG_SKIPPING"
      fi
      echo
    else
      printf "$MSG_DIR_NOT_FOUND" "$dir"
    fi
  done

  if $QUIET_MODE; then
    exec 1>&3 3>&-
    exec 2>&4 4>&-
    printf "$MSG_TOTAL_CLEANED" "$total_cleaned"
  else
    echo
    echo "$MSG_COMPLETE"
    printf "$MSG_TOTAL_CLEANED" "$total_cleaned"
    echo "$MSG_GOODBYE"
  fi
}
