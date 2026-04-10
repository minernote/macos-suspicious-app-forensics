# macOS Suspicious App Forensics

Static triage workflow for suspicious macOS `.dmg`, `.app`, and `.pkg` samples.

This repository helps security engineers, researchers, and AI agents answer a practical question safely:

"Is this macOS installer or app just cracked/tampered, or does it show signs of backdoor, persistence, credential access, or host risk?"

The workflow is designed for read-only static analysis first. It avoids executing the sample on the host and separates:
- what is proven
- what is suspicious
- what is not proven
- what requires deeper dynamic analysis in an isolated VM

## What problem this solves

When people inspect suspicious macOS software, especially cracked apps or shared DMGs, they often make one of two mistakes:

1. They trust the sample because antivirus does not detect anything.
2. They overclaim malware or wallet theft based on generic strings like `private key`, `upload`, `POST`, `Phantom`, or `Backpack`.

This repo gives you a structured workflow to avoid both mistakes.

It helps you determine whether a sample shows evidence of:
- non-official signing or repackaging
- injected dylibs or patch loaders
- extra files not present in the official build
- suspicious network, credential, or persistence capabilities
- host residual artifacts after prior execution

It also teaches you how to avoid false positives.

## Who this is for

- Security researchers triaging macOS samples
- Incident responders checking whether a downloaded app is merely cracked or more dangerous
- AI agent builders who want a repeatable safety workflow before installing third-party tools
- Power users who receive suspicious DMGs and want evidence-based answers

## What is included

- `SKILL.md` — the full Hermes skill / workflow
- `references/false-positives.md` — common misleading strings and how to interpret them
- `references/publish-checklist.md` — checklist for publishing the skill or adapting it publicly
- `references/qiuchenly-inject.yar` — focused heuristic YARA starter rule for one observed patch/injection family
- `templates/report-sample.md` — report template for final conclusions

## What this workflow does

The workflow is optimized for static triage and host-side safety.

Core steps:
1. Hash the sample and record metadata
2. Mount DMGs read-only
3. Verify codesign, TeamIdentifier, and Gatekeeper context
4. Compare the sample bundle against an official installed build when available
5. Inspect injected dylibs and dynamic-link relationships with `otool -L`
6. Scan with ClamAV and focused YARA rules
7. Extract strings carefully and separate real indicators from noise
8. Search for persistence and residual host artifacts
9. Produce a verdict that clearly separates proof from uncertainty

## What this workflow does NOT do

This repository does not promise perfect malware detection.

It does not:
- prove a sample is safe just because AV is clean
- prove theft or exfiltration from generic API strings alone
- replace sandboxed dynamic analysis
- replace memory forensics or network telemetry
- replace reverse engineering when the sample is highly targeted

Use it as a disciplined first-pass triage framework.

## Typical use cases

### 1. Cracked commercial app
You downloaded a "pre-activated" macOS app and want to know:
- is it just license bypass / patch injection?
- did it replace main binaries?
- did it add extra loaders or helper tools?
- are there clear signs of persistence or credential targeting?

### 2. Shared DMG from Telegram / Discord / forum
Someone sent a DMG and said it is safe. You want a documented review before even considering installation.

### 3. AI agent package vetting
You want an agent or assistant to inspect external macOS artifacts in a reproducible way instead of making vague claims.

### 4. Host contamination check
You already mounted or partially ran a sample and want to scan for obvious launch items, helper tools, and residual files.

## Quick start

### Option A: Use as a Hermes skill
If you are using Hermes Agent, place or load this skill and run it against a sample path.

Input:
- sample path
- optional official app path for comparison

Expected output:
- risk level
- proven tampering signals
- no-evidence findings for theft/persistence in this pass
- unknowns and limits
- recommended next action

### Option B: Use manually as a standalone checklist

Example skeleton:

```bash
# 1. Hash sample
shasum -a 256 suspicious.dmg

# 2. Mount read-only
hdiutil attach -readonly -nobrowse -noverify -mountpoint /tmp/sample-mount suspicious.dmg

# 3. Check signing
codesign -dv --verbose=4 "/tmp/sample-mount/Suspicious App.app" 2>&1
spctl -a -vv --type exec "/tmp/sample-mount/Suspicious App.app" 2>&1

# 4. Compare against official build if present
otool -L "/tmp/sample-mount/Suspicious App.app/Contents/MacOS/AppBinary"

# 5. Scan with ClamAV / YARA
clamscan --infected --recursive suspicious.dmg
clamscan --infected --recursive /tmp/sample-mount
yara -r references/qiuchenly-inject.yar /tmp/sample-mount

# 6. Detach
hdiutil detach /tmp/sample-mount
```

For a complete workflow and interpretation model, see `SKILL.md`.

## How to interpret results correctly

### Good evidence
High-signal indicators include:
- non-official signing authority
- missing or unexpected TeamIdentifier
- main executables explicitly linked to suspect dylibs
- suspect-only files absent from official builds
- patch or injection function names
- unexpected helper tools, launch daemons, or persistence files

### Weak evidence
Weak signals should not be used alone to claim compromise:
- generic `private key` strings from crypto libraries
- generic `upload`, `POST`, `zip`, `tar` strings
- generic browser/app names like `Arc`, `Phantom`, `Backpack`
- normal Keychain or pasteboard APIs used by legitimate apps

This distinction matters. A disciplined report should say:
- "I proved patch injection"
- not "I proved wallet theft" unless exact targeting evidence exists

## Output model

A good final report should contain:
- sample path and SHA256
- comparison target
- proven tampering evidence
- suspicious but unproven indicators
- no-evidence findings in this pass
- limitations
- install recommendation
- next safest action

Use `templates/report-sample.md` as a starting point.

## Suggested verdict buckets

Use these four buckets consistently:
- Proven benign behavior
- Proven tampering / injection
- No evidence found for theft / persistence in this pass
- Unknown / cannot prove without dynamic analysis

This keeps reports useful and honest.

## Example question this repo helps answer

Instead of vaguely asking:
- "Does this cracked app have a virus?"

You can answer more precisely:
- Is it signed by the official vendor?
- Does it add non-official dylibs?
- Were the main binaries modified to load injected code?
- Did we find exact signs of persistence?
- Did we find exact wallet/browser-targeting logic?
- Did we find obvious host residual artifacts?
- What remains unproven without sandbox execution?

## Safety notes

- Never execute suspicious samples on your daily driver if you can avoid it.
- Prefer a disposable VM for deeper dynamic analysis.
- Disable shared folders, clipboard sync, and drag-and-drop when analyzing risky samples in a VM.
- Treat "no AV hit" as one data point, not a verdict.

## Limitations

This repository is intentionally static-analysis-first.

That means it may miss:
- logic hidden behind runtime decryption
- staged payloads fetched only after launch
- environment-aware behavior
- targeted credential theft that does not leave obvious strings

If the sample is high-risk, the correct next step is isolated dynamic analysis, not overconfidence.

## Why this repo exists

This repo was created after a real-world triage case where a macOS cracked app clearly showed third-party injection and tampering, but the harder question was more nuanced:

"Did we actually prove asset theft or only prove patch injection?"

That distinction is exactly what this workflow is built to preserve.

## Contributing

Contributions are welcome for:
- better YARA starter rules
- more false-positive examples
- macOS-specific persistence checks
- improved report templates
- safe, evidence-based language improvements

Please keep the core philosophy intact:
- do not overclaim
- separate proof from suspicion
- keep host safety first

## License

MIT
