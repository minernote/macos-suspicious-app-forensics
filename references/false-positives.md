# Common False Positives in macOS Suspicious App Forensics

Do not overclaim from these strings alone:

1. `private key`
Usually comes from TLS / certificate / crypto libraries, not proof of wallet or SSH key theft.

2. `Phantom`, `Backpack`, `Arc`
May refer to device tables, unrelated app/framework strings, or general UI components. Require path-level evidence before calling them wallet/browser targeting.

3. `zip`, `tar`, `POST`, `upload`
Common in archive handling, error reporting, telemetry, or file transfer. Treat as capability only, not malicious intent by themselves.

4. `SecItemCopyMatching`, `Keychain`, `NSPasteboard`
These are sensitive APIs, but many legitimate desktop apps use them. Look for exact target paths, credential names, browser profile references, or exfil endpoints.

5. `spctl` failures on mounted apps
Temporary mount paths and sandbox/context issues can produce misleading `spctl` errors. Compare with codesign and official builds instead of relying on `spctl` alone.

Escalate only when multiple signals align:
- suspect-only file absent from official build
- injected dylib linkage
- non-official signing authority
- explicit credential or wallet target paths
- persistence artifacts or concrete exfil endpoints
