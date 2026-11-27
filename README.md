# Phrase Client

Flutter client for Phrase — learn phrases and words from movies and shows.

## Web deployment (GitHub Actions → Vercel)

| Branch | Result |
| --- | --- |
| `main` | Production deployment |
| `deploy` | Preview deployment (development branch) |

Both build the Flutter web app in GitHub Actions and deploy the prebuilt
artifact to Vercel. See `.github/workflows/deploy.yml` and `vercel.json`.

### Required GitHub secrets

Add these under **Settings → Secrets and variables → Actions**:

| Secret | Where to get it |
| --- | --- |
| `BACKEND_HOST` | Production backend base URL, including the `/api` suffix, e.g. `https://api.example.com/api` |
| `BACKEND_HOST_PREVIEW` | *Optional.* Backend for `deploy` branch previews; falls back to `BACKEND_HOST` |
| `VERCEL_TOKEN` | Vercel account settings → Tokens (or `vercel tokens add`) |
| `VERCEL_ORG_ID` | From `.vercel/project.json` after `vercel link` |
| `VERCEL_PROJECT_ID` | From `.vercel/project.json` after `vercel link` |

The resolved backend host is passed to the build as
`--dart-define=BACKEND_HOST=...` and baked into the app. It is read in
`lib/core/network/api_constants.dart` via `String.fromEnvironment`. The workflow
fails fast if it is missing.

### Vercel project setup

1. Create a Vercel project for this repository (it does not need to be linked
   for auto-deploys — `vercel.json` sets `git.deploymentEnabled` to `false` so
   only GitHub Actions deploys).
2. Run `vercel link` locally and copy `orgId` / `projectId` into the secrets
   above.
3. Set the Framework Preset to **Other** (the build command lives in
   `vercel.json`).

`vercel.json` also adds an SPA fallback rewrite so `go_router` deep links work
on refresh, and uses `build/web` as the output directory.

### Local / manual build

```bash
flutter build web --release --dart-define=BACKEND_HOST=https://api.example.com/api
```

Without the define, the app falls back to `http://localhost:8000/api`.
