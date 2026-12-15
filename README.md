# Linux Digital Footprint & Forensics Investigator

A menu-driven Bash project for introductory Linux system auditing and digital-forensics practice. It runs on Ubuntu Linux, including Ubuntu virtual machines in VMware Workstation.

> **Educational use only:** This tool is intended for read-oriented inspection. Only investigate files, directories, and systems you own or are explicitly authorized to inspect. It does not bypass permissions or modify evidence files. The report generator writes a report under `reports/`.

## Features

1. **Recent File Activity** — searches a chosen directory for files modified within a user-selected number of minutes and displays metadata.
2. **Permission Security Audit** — identifies regular files with the world-writable permission bit set.
3. **File Integrity Checker** — calculates a SHA-256 hash and optionally compares it with a previously recorded hash.
4. **Login Activity Investigation** — displays the current user, active sessions, and recent login history when the `last` utility and accounting records are available.
5. **Process Investigation** — displays running processes, sorts by CPU use, takes a one-time `top` snapshot, and searches for a process name.
6. **Automated Report Generator** — saves a timestamped text report in `reports/`.

## Requirements

- Ubuntu Linux (physical installation or virtual machine)
- Bash
- Nano or another text editor
- Standard Linux utilities: `find`, `stat`, `sha256sum`, `whoami`, `who`, `ps`, `top`, `pgrep`, `date`, `hostname`, `uname`, `awk`, and `head`
- `last` is optional. Some Ubuntu installations may not include it or may not have login history records.

## Project Structure

```text
linux-digital-footprint-forensics-investigator/
├── investigator.sh
├── README.md
├── reports/
│   └── .gitkeep
└── test_evidence/
    ├── sample1.txt
    ├── sample2.txt
    ├── sample3.txt
    └── security_test.txt
```

## Installation and Usage

Clone the repository:

```bash
git clone https://github.com/YOUR-USERNAME/linux-digital-footprint-forensics-investigator.git
cd linux-digital-footprint-forensics-investigator
```

Make the script executable:

```bash
chmod +x investigator.sh
```

Run the program:

```bash
./investigator.sh
```

Alternatively, run it with Bash:

```bash
bash investigator.sh
```

## Menu

```text
1. Recent File Activity
2. Permission Security Audit
3. File Integrity Checker (SHA-256)
4. Login Activity Investigation
5. Process Investigation
6. Generate Full Investigation Report
7. Exit
```

## Testing

### 1. Check Bash syntax

```bash
bash -n investigator.sh
```

No output indicates that Bash did not report syntax errors.

### 2. Recent file activity

Choose option 1 and provide a directory you are authorized to inspect. For the included sample files, you can enter the absolute path to this repository's `test_evidence` directory.

### 3. Permission audit

To test detection of a world-writable file, from the repository root run:

```bash
chmod o+w test_evidence/security_test.txt
```

Choose option 2 and enter `test_evidence` (or its absolute path). After the test, restore the original test-file permission:

```bash
chmod o-w test_evidence/security_test.txt
```

### 4. SHA-256 integrity check

Choose option 3 and enter:

```text
test_evidence/sample1.txt
```

Copy the displayed SHA-256 value. Run option 3 again and paste only the hash value at the previous-hash prompt. A matching hash should be reported as verified.

### 5. Login and process investigation

Choose options 4 and 5. Login history may be empty or unavailable depending on the Ubuntu image and installed accounting utilities.

### 6. Generate a report

Choose option 6. The report is saved in `reports/` with a date-and-time filename. View reports with:

```bash
ls -lh reports/
```

Open a report with Nano:

```bash
nano reports/NAME_OF_REPORT.txt
```

## Important Notes

- Use absolute directory paths if a relative path does not work from your current location.
- The permission audit reports the world-writable permission bit; it does not automatically fix permissions.
- A SHA-256 hash comparison only provides a useful integrity check when the previous hash came from a trusted earlier state.
- The report generator collects metadata and hashes from this repository's `test_evidence/` folder. It does not claim to create a full forensic disk image or preserve a formal chain of custody.
- The generated report files are intentionally not committed by default; `.gitignore` keeps generated reports out of Git while preserving the `reports/` folder.

## Technologies and Linux Commands

- **Bash** — menu, variables, input, functions, loops, conditionals, and case selection
- **find** — file discovery
- **stat** — file metadata
- **sha256sum** — cryptographic file hash
- **whoami**, **who**, **last** — user and login information
- **ps**, **top**, **pgrep** — process information
- **date**, **hostname**, **uname** — system details
- **awk**, **head** — text processing
- **chmod** — test permission changes

## Author

**Muhammad Bilal Ashraf**  
BS Computer Science Student  
Barani Institute of Sciences, Burewala Campus

## License

This project is provided for academic and educational use. Add a license file if you want to publish it under a specific open-source license.
