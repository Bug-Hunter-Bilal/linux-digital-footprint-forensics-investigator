#!/usr/bin/env bash

# Linux Digital Footprint & Forensics Investigator
# Educational, read-oriented Linux auditing tool.
# Investigate only files and directories you own or are authorized to inspect.

set -o pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"
TEST_DIR="$PROJECT_DIR/test_evidence"

mkdir -p "$REPORT_DIR" "$TEST_DIR"

pause_screen() {
    echo
    read -r -p "Press Enter to return to the main menu..." _
}

valid_directory() {
    local directory="$1"
    if [[ ! -d "$directory" ]]; then
        echo "Error: directory does not exist."
        return 1
    fi
    if [[ ! -r "$directory" || ! -x "$directory" ]]; then
        echo "Error: you do not have permission to read/search this directory."
        return 1
    fi
    return 0
}

recent_file_activity() {
    local target minutes file count=0
    echo
    echo "===== RECENT FILE ACTIVITY ====="
    read -r -p "Enter directory path to investigate: " target
    if ! valid_directory "$target"; then
        return
    fi

    read -r -p "Show files modified within how many minutes? [1440]: " minutes
    minutes="${minutes:-1440}"
    if [[ ! "$minutes" =~ ^[0-9]+$ ]] || (( minutes < 1 )); then
        echo "Please enter a positive whole number of minutes."
        return
    fi

    echo
    echo "Files modified within the last $minutes minute(s):"
    echo "-----------------------------------------------"
    while IFS= read -r -d '' file; do
        ((count+=1))
        echo
        echo "File: $file"
        stat -c 'Size: %s bytes | Owner: %U | Permissions: %A | Modified: %y' -- "$file" 2>/dev/null \
            || echo "Could not read metadata for this file."
    done < <(find "$target" -type f -mmin "-$minutes" -print0 2>/dev/null)

    echo
    echo "Total matching files: $count"
    if (( count == 0 )); then
        echo "No matching files were found (or access was restricted)."
    fi
}

permission_security_audit() {
    local target file count=0
    echo
    echo "===== PERMISSION SECURITY AUDIT ====="
    read -r -p "Enter directory path to audit: " target
    if ! valid_directory "$target"; then
        return
    fi

    echo
    echo "Checking for files with the world-writable permission bit..."
    echo "-----------------------------------------------------------"
    while IFS= read -r -d '' file; do
        ((count+=1))
        printf 'WARNING: World-writable file: %s\n' "$file"
        stat -c 'Permissions: %A | Owner: %U | Group: %G' -- "$file" 2>/dev/null
    done < <(find "$target" -type f -perm -0002 -print0 2>/dev/null)

    if (( count == 0 )); then
        echo "No world-writable regular files were found in the accessible search area."
    else
        echo
        echo "Total world-writable files found: $count"
    fi
    echo
    echo "Note: This audit reports permission bits; it does not change permissions."
}

file_integrity_checker() {
    local file current_hash old_hash
    echo
    echo "===== FILE INTEGRITY CHECKER (SHA-256) ====="
    read -r -p "Enter file path: " file

    if [[ ! -f "$file" ]]; then
        echo "Error: file does not exist or is not a regular file."
        return
    fi
    if [[ ! -r "$file" ]]; then
        echo "Error: you do not have permission to read this file."
        return
    fi
    if ! command -v sha256sum >/dev/null 2>&1; then
        echo "Error: sha256sum is not available on this system."
        return
    fi

    current_hash="$(sha256sum -- "$file" | awk '{print $1}')"
    echo
    echo "File: $file"
    echo "Current SHA-256: $current_hash"
    echo
    read -r -p "Enter previous SHA-256 hash (or press Enter to skip): " old_hash

    if [[ -z "$old_hash" ]]; then
        echo "No previous hash provided. Save the current hash for a future comparison."
    elif [[ "$current_hash" == "$old_hash" ]]; then
        echo "RESULT: File integrity verified. The hash matches."
    else
        echo "WARNING: Hash mismatch. The file may have changed since the previous hash was recorded."
    fi
}

login_activity_investigation() {
    echo
    echo "===== LOGIN ACTIVITY INVESTIGATION ====="
    echo
    echo "Current user:"
    whoami

    echo
    echo "Currently logged-in sessions:"
    if command -v who >/dev/null 2>&1; then
        who
    else
        echo "The 'who' command is unavailable."
    fi

    echo
    echo "Recent login history (up to 10 records):"
    if command -v last >/dev/null 2>&1; then
        last -n 10 2>&1 || echo "Login history could not be read."
    else
        echo "The 'last' utility is not installed on this Ubuntu system."
        echo "This section is optional and depends on system login-accounting tools."
    fi
}

process_investigation() {
    local process_name
    echo
    echo "===== PROCESS INVESTIGATION ====="

    echo
    echo "1. Current running processes (first 10 lines):"
    ps aux | head -n 10

    echo
    echo "2. Top CPU-consuming processes (first 6 lines):"
    ps aux --sort=-%cpu | head -n 6

    echo
    echo "3. One-time system process snapshot:"
    if command -v top >/dev/null 2>&1; then
        top -b -n 1 | head -n 10
    else
        echo "The 'top' command is unavailable."
    fi

    echo
    read -r -p "Enter process name to search (or press Enter to skip): " process_name
    if [[ -z "$process_name" ]]; then
        echo "Process search skipped."
    elif pgrep -a -f -- "$process_name"; then
        :
    else
        echo "No matching process found."
    fi
}

generate_report() {
    local report_file
    report_file="$REPORT_DIR/investigation_report_$(date +%Y%m%d_%H%M%S).txt"

    {
        echo "======================================================"
        echo " LINUX DIGITAL FOOTPRINT & FORENSICS INVESTIGATOR"
        echo "======================================================"
        echo "Investigation date: $(date)"
        echo "Hostname: $(hostname)"
        echo "Current user: $(whoami)"
        echo "System: $(uname -a)"
        echo
        echo "IMPORTANT: This is an educational system-inspection report."
        echo "Only authorized files and system information should be examined."
        echo
        echo "======================================================"
        echo "1. TEST EVIDENCE FILES AND METADATA"
        echo "======================================================"
        if [[ -d "$TEST_DIR" ]]; then
            find "$TEST_DIR" -type f -print 2>/dev/null
            echo
            find "$TEST_DIR" -type f -exec stat -c 'File: %n | Size: %s bytes | Owner: %U | Permissions: %A | Modified: %y' {} \; 2>/dev/null
        else
            echo "Test evidence directory not found."
        fi

        echo
        echo "======================================================"
        echo "2. WORLD-WRITABLE FILE PERMISSION FINDINGS"
        echo "======================================================"
        find "$TEST_DIR" -type f -perm -0002 -print 2>/dev/null
        echo "No output above means no matching world-writable files were found in the test folder."

        echo
        echo "======================================================"
        echo "3. SHA-256 HASHES OF TEST EVIDENCE FILES"
        echo "======================================================"
        if command -v sha256sum >/dev/null 2>&1; then
            find "$TEST_DIR" -type f -exec sha256sum {} + 2>/dev/null
        else
            echo "sha256sum is unavailable."
        fi

        echo
        echo "======================================================"
        echo "4. LOGIN ACTIVITY"
        echo "======================================================"
        echo "Current user: $(whoami)"
        if command -v who >/dev/null 2>&1; then who; else echo "who utility unavailable."; fi
        echo
        if command -v last >/dev/null 2>&1; then
            last -n 10 2>&1
        else
            echo "last utility unavailable; login history not included."
        fi

        echo
        echo "======================================================"
        echo "5. PROCESS INFORMATION"
        echo "======================================================"
        ps aux --sort=-%cpu | head -n 10

        echo
        echo "======================================================"
        echo "END OF REPORT"
        echo "======================================================"
    } > "$report_file"

    echo
    echo "Investigation report generated successfully."
    echo "Saved to: $report_file"
}

show_menu() {
    clear
    echo "=================================================="
    echo " LINUX DIGITAL FOOTPRINT & FORENSICS INVESTIGATOR"
    echo "=================================================="
    echo "1. Recent File Activity"
    echo "2. Permission Security Audit"
    echo "3. File Integrity Checker (SHA-256)"
    echo "4. Login Activity Investigation"
    echo "5. Process Investigation"
    echo "6. Generate Full Investigation Report"
    echo "7. Exit"
    echo "=================================================="
}

main() {
    local choice
    while true; do
        show_menu
        read -r -p "Enter your choice [1-7]: " choice
        case "$choice" in
            1) recent_file_activity; pause_screen ;;
            2) permission_security_audit; pause_screen ;;
            3) file_integrity_checker; pause_screen ;;
            4) login_activity_investigation; pause_screen ;;
            5) process_investigation; pause_screen ;;
            6) generate_report; pause_screen ;;
            7) echo "Exiting investigator. Goodbye."; break ;;
            *) echo "Invalid option. Please choose 1-7."; pause_screen ;;
        esac
    done
}

main "$@"
