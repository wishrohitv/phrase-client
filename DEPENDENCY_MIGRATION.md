# Dependency migration — 2026-11-20

Migrated all outdated/discontinued Flutter packages to current, maintained
releases. Web is the primary target, Android second; both are verified below.

## Direct dependencies

| Package | Before | After | Reason |
|---|---|---|---|
| `cached_network_image` | 3.4.1 | **`cached_network_image_ce` 4.13.2** | Replaced with the maintained Community Edition fork (per project decision). Active development, explicit web implementation (IndexedDB via `hive_ce`), no discontinued transitive deps. |
| `flutter_markdown` | 0.7.6+2 | **`flutter_markdown_plus` 1.0.12** | `flutter_markdown` is **discontinued**; `flutter_markdown_plus` is its maintained drop-in replacement. Same widget API (`MarkdownBody`, `MarkdownStyleSheet`), same `markdown` 7.x engine. |
| `flutter_secure_storage` | 9.2.4 | 11.2.0 | Removes discontinued transitive `js` and `flutter_secure_storage_macos`; web impl now uses `dart:js_interop` + `localStorage`. |
| `flutter_riverpod` | 2.6.1 | 3.5.0 | Major upgrade. |
| `go_router` | 14.8.1 | 18.1.4 | Major upgrade; existing route API unchanged. |
| `google_fonts` | 6.2.1 | 9.0.0 | Major upgrade. |
| `shimmer` | 3.0.0 | 4.0.0 | Major upgrade. |
| `dio` | 5.8.0+1 | 5.11.1 | Latest 5.x. |
| `uuid` | 4.5.1 | 4.6.0 | Latest 4.x. |
| `intl` | 0.19.0 | 0.20.3 | Latest; default-locale `DateFormat` constructors used, so no locale init needed. |
| `cupertino_icons` | 1.0.8 | 2.0.0 | Latest. |

`flutter pub outdated` now reports **all direct and dev dependencies up to date**
(only SDK-pinned transitives `material_color_utilities` / `test_api` lag, which
cannot be bumped from this app). No discontinued packages remain.

## Code migration

- All `package:cached_network_image/cached_network_image.dart` imports →
  `package:cached_network_image_ce/cached_network_image.dart` (8 files). The fork
  keeps the original library filename and `CachedNetworkImage` widget API.
  - Deprecated `errorWidget:` → `errorBuilder:` (new `ImageErrorWidgetBuilder`
    signature: `(context, error, stackTrace)`).
- `package:flutter_markdown/flutter_markdown.dart` →
  `package:flutter_markdown_plus/flutter_markdown_plus.dart` (1 file).
- `AndroidOptions(encryptedSharedPreferences: true)` → `AndroidOptions()`:
  the flag was removed in v11; AES-GCM + RSA-OAEP key wrapping is now the
  secure default. minSdk 24 (Flutter default) satisfies the plugin's minSdk 24.
- `google_fonts` 9 builds its `*TextTheme` helpers on the new `material_ui`
  package, whose `TextTheme` is a distinct type from the SDK's. `AppTheme` now
  builds a Flutter `TextTheme` directly from the (shared) Google Fonts
  `TextStyle`s, preserving every explicit style plus `displaySmall`.
- Riverpod 3 removed `StateProvider` / `StateNotifierProvider` from its main
  export. `lib/core/providers/app_providers.dart` imports the officially shipped
  `package:flutter_riverpod/legacy.dart` compatibility layer, so all existing
  providers and notifiers keep their exact behaviour on Riverpod 3.

## Platform compatibility

- **Web (primary):** `flutter_secure_storage_web` 2.1.1 uses `dart:js_interop`
  (no discontinued `js` package); `cached_network_image_ce` selects an
  IndexedDB-backed `DefaultCacheManager` via `dart.library.js_interop`, so the
  non-web-only `path_provider` code path is never used. `go_router` and
  `flutter_secure_storage` register their web plugins automatically.
- **Web insecure-context runtime fix:** `flutter_secure_storage` uses WebCrypto,
  which browsers only expose on HTTPS or `localhost`. Serving `build/web` from
  any other plain-HTTP origin threw
  `UnsupportedError: FlutterSecureStorageWeb only works in secure contexts`
  (red error overlay). `TokenStorage` now checks `window.isSecureContext` via a
  conditional import (`token_storage_fallback_web.dart` /
  `token_storage_fallback_io.dart`) and transparently falls back to browser
  `localStorage` on insecure origins, so the app works on LAN/dev servers.
  Tokens are unencrypted in that fallback — deploy over HTTPS in production.
  `WebOptions` cannot bypass this; it only configures key wrapping.
- **Android (secondary):** `flutter_secure_storage` 11 requires minSdk 24,
  matching `flutter.minSdkVersion` in `android/app/build.gradle.kts`.

## Verification

```bash
flutter pub get        # no discontinued packages
flutter pub outdated   # all direct/dev dependencies up to date
flutter analyze        # No issues found
flutter test           # all tests passed
flutter build web --release   # ✓ Built build/web
flutter build apk --release   # ✓ app-release.apk (57.6MB)
```

Extra web check: served `build/web` over plain HTTP on `10.164.242.239` (not a
secure context) and loaded it in headless Chrome — app rendered with **no**
`UnsupportedError`, including with a seeded plugin-format encrypted token that
previously triggered the crash.
