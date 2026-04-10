# macOS Suspicious App Forensics

Open-source skill and reference bundle for triaging suspicious macOS DMG/APP samples without executing them.

Contents:
- `SKILL.md` — operational workflow
- `references/false-positives.md` — how to avoid overclaiming
- `references/publish-checklist.md` — release guardrails
- `references/qiuchenly-inject.yar` — example heuristic rule
- `templates/report-sample.md` — report scaffold

Core ideas:
- mount read-only
- compare against official build
- verify signing and dylib linkage
- use ClamAV/YARA as supporting evidence, not proof of safety
- separate proven tampering from unproven theft claims
