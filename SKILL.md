---
name: macos-suspicious-app-forensics
version: 1.1.0
description: Static forensic workflow for suspicious macOS DMG/APP samples. Hash, mount read-only, verify signing, compare with official builds, scan with ClamAV/YARA, check injected dylibs, assess host residual risk, and avoid overclaiming wallet-stealer evidence.
---

# macOS Suspicious DMG/APP Forensics

Use this skill when a user sends a macOS `.dmg`, `.pkg`, or `.app` and asks whether it is safe, backdoored, tampered, or suitable to install.

Principles:
- Never execute the sample.
- Prefer read-only mount + static analysis.
- Compare against an official installed build when available.
- Distinguish `no AV hit` from `safe`.
- Report what is proven, what is suspicious, and what remains unproven.
- Be especially careful not to overclaim wallet theft from generic strings.

Linked files:
- `references/false-positives.md` — common misleading strings and how to interpret them
- `references/publish-checklist.md` — what to verify before public release
- `references/qiuchenly-inject.yar` — focused heuristic YARA starter rule for this sample family
- `templates/report-sample.md` — standardized final report structure

## Inputs
- Sample path
- Optional official app path for comparison, usually `/Applications/<App>.app`

## Workflow

1. Baseline the sample
- Compute SHA256 of the sample.
- Record file size and mtime.
- Check whether ClamAV, YARA, Homebrew, and VMware tools are installed when relevant.

2. Mount safely
- DMG: `hdiutil attach -readonly -nobrowse -noverify -mountpoint <tmp>`
- Never launch the installer or app.
- Detach after analysis.

3. Trust and signing checks
- Run `codesign -dv --verbose=4 <app> 2>&1`
- Run `spctl -a -vv --type exec <app> 2>&1`
- Extract:
  - Authority chain
  - TeamIdentifier
  - Identifier
  - Runtime / hardened runtime hints
- Compare with the official app if present.

4. Identify suspect-only files
- Compare bundle file lists between sample app and official app.
- Flag extra dylibs, renamed binaries, helper tools, launch daemons, scripts.
- High-signal names include: `CoreInject`, `patch`, `inject`, `qcly`, `helper`, `launchdaemon`, `LaunchAgents`, `PrivilegedHelperTools`.

5. Dynamic-link and string evidence
- Use `otool -L` on key executables and look for injected dylibs.
- Extract strings from suspect-only binaries and look for:
  - crack / patch markers: `license`, `patchVersion`, `readLicense`, `inject`
  - persistence: `launchctl`, `LaunchAgents`, `LaunchDaemons`, `SMJobBless`
  - credential access: `SecItemCopyMatching`, `Keychain`, `NSPasteboard`
  - exfil / networking: `NSURLSession`, `CFNetwork`, `multipart/form-data`, webhook/Telegram/Discord domains
  - wallet / asset theft indicators: wallet names, browser profile paths, seed phrase / mnemonic / private key harvesting strings
- Do not overclaim from generic framework strings. Prefer exact path-like or workflow-like indicators.

6. Malware scanning
- If ClamAV is available, update signatures with `freshclam` into a user-writable DB path.
- Scan both the original DMG and mounted contents with `clamscan --infected --recursive`.
- If YARA is available, run a focused heuristic rule for the observed sample family and capture exact hits.
- Interpret carefully:
  - AV/YARA hit => stronger evidence
  - no AV hit => not a clean bill of health

7. Host residual scan
- Check for leftover files or persistence under:
  - `/Applications`
  - `/Library/LaunchDaemons`
  - `/Library/PrivilegedHelperTools`
  - `/Library/Application Support`
  - `~/Library/LaunchAgents`
  - `~/Library/Application Support`
- Search for sample family names and injected dylib names.
- Check running processes for those markers.

8. Verdict framing
Use four buckets:
- Proven benign behavior
- Proven tampering / injection
- No evidence found for theft / persistence in this pass
- Unknown / cannot prove without dynamic analysis

Recommended phrasing:
- `ClamAV did not detect a known malware family, but the sample is still untrusted because ...`
- `I found license-patch injection, but I did not prove wallet theft or exfiltration in this static pass.`

## High-signal evidence examples
- Non-official signing authority or missing TeamIdentifier
- Main executables explicitly linked against suspect dylibs
- Suspect-only files absent from official builds
- Function names for license bypass, injection UI, or patch versioning
- Persistence files or helper tools that do not exist in the official build

## Pitfalls
- Generic strings like `private key`, `POST`, `Arc`, `Backpack`, `Phantom`, `zip`, `tar` often produce false positives from crypto libs, device tables, GUI APIs, or archiver code.
- Official commercial apps may legitimately include Keychain, clipboard, upload, or networking APIs.
- `spctl` on a temporary mounted path can fail for sandbox/context reasons; do not rely on it alone.
- Absence of wallet-drainer strings does not prove the sample cannot be malicious.

## Verification checklist
- Sample hash recorded
- Mounted read-only only
- Detached cleanly
- Signing compared against official build
- Suspect-only files listed
- Injected dylib linkage checked
- ClamAV/YARA results captured
- Host residual scan completed
- Final verdict clearly separates proven facts from uncertainty

## Good final output format
- Risk level
- What is proven
- What is not proven
- Whether install is recommended
- Whether host shows residual infection indicators
- Next safest action: delete, quarantine, or deeper dynamic analysis in isolated VM only
