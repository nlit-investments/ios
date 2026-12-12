# nlit

This repository ships with placeholder values in place of real secrets and private
information. Before building or distributing the app, replace each placeholder below
with the real value for your environment.

## Placeholders to replace

### 1. Google OAuth client ID

- **File:** `nlit/Services/GoogleOAuthService.swift`
- **Placeholder:** `000000000000-placeholder.apps.googleusercontent.com`
- **Replace with:** your Google OAuth client ID from the Google Cloud Console
  (format: `<project-number>-<random>.apps.googleusercontent.com`).

### 2. API base URL

- **File:** `nlit/Services/APIConfiguration.swift`
- **Placeholder:** `https://example.com` (in both the `DEBUG` and release branches)
- **Replace with:** the real API host, e.g. `https://api.yourdomain.com`.

### 3. Support email

- **File:** `nlit/Views/SettingsView.swift` (around the `mailto:` link)
- **Placeholder:** `support@example.com`
- **Replace with:** your real support email address.

### 4. Apple Developer Team ID

- **File:** `nlit.xcodeproj/project.pbxproj`
- **Placeholder:** `DEVELOPMENT_TEAM = XXXXXXXXXX;` (4 occurrences)
- **Replace with:** your 10-character Apple Developer Team ID, or set the team in
  Xcode under *Signing & Capabilities* (this updates the file automatically).

### 5. Bundle identifier / URL name

- **File:** `nlit.xcodeproj/project.pbxproj`
- **Placeholder:** `com.example.nlit` (4 occurrences: `PRODUCT_BUNDLE_IDENTIFIER` and
  `CFBundleURLName`)
- **Replace with:** your real bundle identifier, e.g. `com.yourcompany.nlit`.

### 6. Local network exception (App Transport Security)

- **File:** `nlit.xcodeproj/project.pbxproj` (`INFOPLIST_KEY_NSAppTransportSecurity`)
- **Placeholder:** `192.0.2.1`
- **Replace with:** the LAN IP of your development backend, or remove this
  exception entirely if you do not test against a local server.

### 7. Xcode user data folder

- **Path:** `nlit.xcodeproj/xcuserdata/tempuser.xcuserdatad/`
- **Replace with:** the folder is named after your macOS user. Xcode will recreate
  it automatically per-user. You can delete it from version control; it does not
  need a real value to build.

## Quick check

After replacing the values, confirm none of the placeholders remain:

```sh
grep -rIn -E "example\.com|XXXXXXXXXX|000000000000-placeholder|192\.0\.2\.1" . \
  --exclude-dir=.git
```

## Notes

- Do **not** commit real secrets or private information back to the repository.
- Prefer injecting environment-specific values via `.xcconfig` files or build
  settings rather than hard-coding them in source.
