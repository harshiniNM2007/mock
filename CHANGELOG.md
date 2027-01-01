# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4873ce4] - 2027-01-01 12:12:12 IST

- **Progression**: `838ed8a` --> `9f91c19` --> `4873ce4`
- **Old Commit Hash**: `838ed8a` (changelog commit: `9f91c19`)
- **New Commit Hash**: `4873ce4`
- **Timestamp (IST)**: `2027-01-01 12:12:12 IST`
- **Commit Message**: `fix: show all medicine expiry warnings`

### Progression Summary
Separated expired medicines and those expiring within 30 days into distinct Alerts sections.
Added a later-expiry section so the Alerts screen lists every saved medicine's expiry information.
Made expiry warnings include the date and a clear countdown, including singular-day and due-today labels.
Added widget coverage for expired, expiring-soon, and later expiry dates.

### Keylogger Report
Untracked Windows keylogger logs exist; their contents were not read.
Keylogger logs were excluded from the MedCabinet commit.
No log-to-change comparison was performed.

---

## [838ed8a] - 2027-01-01 11:57:16 IST

- **Progression**: `078e80e` --> `4dea149` --> `838ed8a`
- **Old Commit Hash**: `078e80e` (changelog commit: `4dea149`)
- **New Commit Hash**: `838ed8a`
- **Timestamp (IST)**: `2027-01-01 11:57:16 IST`
- **Commit Message**: `feat: add medicine filters and barcode scanning`

### Progression Summary
Added medicine category and status filters, separate expiry groups, and sorting by expiry date or quantity.
Added camera barcode scanning with an editable barcode value and manual entry fallback.
Persisted barcodes locally, kept older medicine records compatible, and displayed saved barcode values on cards.
Added tests for filters, sorting, barcode persistence, and existing inventory workflows.

### Keylogger Report
Untracked Windows keylogger logs exist; their contents were not read.
Keylogger logs were excluded from the MedCabinet commit.
No log-to-change comparison was performed.

---

## [078e80e] - 2027-01-01 11:10:51 IST

- **Progression**: `6a85c30` --> `3d13f85` --> `078e80e`
- **Old Commit Hash**: `6a85c30` (changelog commit: `3d13f85`)
- **New Commit Hash**: `078e80e`
- **Timestamp (IST)**: `2027-01-01 11:10:51 IST`
- **Commit Message**: `feat: improve medicine search and inventory actions`

### Progression Summary
Added clear medicine-form validation and immediate, case-insensitive search by medicine name.
Clarified card deletion with a confirmation dialog and verified local deletion and dashboard refresh.
Verified medicine details and expiry dates persist locally, and edits update saved records and the visible list.
Added widget tests covering validation, search, editing, deletion, persistence, and statistics.

### Keylogger Report
Windows keylogger logs exist; their contents were not read.
Keylogger logs were excluded from the MedCabinet commit.
No log-to-change comparison was performed.

---

## [6a85c30] - 2026-12-31 15:30:18 IST

- **Progression**: `fc58ad0` --> `398aa40` --> `6a85c30`
- **Old Commit Hash**: `fc58ad0`
- **New Commit Hash**: `6a85c30`
- **Timestamp (IST)**: `2026-12-31 15:30:18 IST`
- **Commit Message**: `feat: capture medicine type strength and storage details`

### Progression Summary
Added medicine type, strength, and storage location to the medicine form and saved record.
Kept quantity, expiry date, and family member fields and displayed the details in medicine cards.
Preserved compatibility with older locally saved records by reading their previous dosage value as strength.
Added widget coverage for saving the new details and compatibility coverage for older records.

### Keylogger Report
The latest Windows log file `2026-12-31__15-02-28.log` exists; its contents were not read.
Keylogger logs were excluded from the medicine-details commit.
No log-to-change comparison was performed to avoid accessing recorded keystrokes.

---

## [fc58ad0] - 2026-12-31 15:05:03 IST

- **Progression**: `a95a8d8` --> `fc58ad0`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `fc58ad0`
- **Timestamp (IST)**: `2026-12-31 15:05:03 IST`
- **Commit Message**: `feat: build MedCabinet family medicine manager`

### Progression Summary
Replaced the rainwater-calculator scaffold with MedCabinet, a family medicine organizer with local inventory storage.
Added Home, Medicines, First Aid, Alerts and Settings destinations with shared blue-and-white styling.
Added dashboard counts for saved, expiring, expired and low-stock medicines, medicine cards, and disposal guidance.
Updated project metadata and documentation, with widget tests for navigation, storage, inventory and dashboard statistics.

### Keylogger Report
The latest Windows log file `2026-12-31__15-02-28.log` exists; its contents were not read.
Keylogger logs were excluded from the MedCabinet commit.
No log-to-change comparison was performed to avoid accessing recorded keystrokes.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
