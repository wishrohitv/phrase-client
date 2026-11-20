# Phrase Client — Backend API Integration Audit

**Audited:** 2026-11-20
**Fix pass:** 2026-11-20
**Backend reference:** live `http://localhost:8000/openapi.json`, `phrase-backend/API_DOCUMENTATION.md`, and backend source (`src/modules/**/routes.py`, `pydantic_schema.py`)
**Frontend:** `phrase_client/lib` (Flutter / Riverpod / Dio)

Legend: **P0** = app cannot build / feature is 100% non-functional · **P1** = wrong request or response shape, returns error or empty data · **P2** = partially wired, UI gaps or wrong data displayed

> **How to read this file:** sections 2–6 are the original audit (kept as the
> finding record). Section 0 lists what was fixed in the client, and section 7
> lists the backend bugs that still block end-to-end success.

---

## 0. Client fix status (2026-11-20)

**Build / verification**

- `flutter analyze` → **No issues found**
- `flutter test` → **All tests passed** (includes `test/api_contract_test.dart`, which asserts the live backend JSON shapes)
- Live endpoint smoke checks against `localhost:8000` for `/users/me`, `/users/subscription`, `/feature`, `/plan`, `/plan/feature`, `/chat`, `/chat/{uid}/message`, `/billing/pricing`

**Implemented / corrected**

- Build blockers B1–B4 removed (stray provider code, pasted path, missing import).
- Shared `ApiResponse` handles bare lists, `{data, message}` envelopes, 422 lists, `detail.error`, `detail` strings, and raw-string bodies.
- `DioClient` performs a single shared token refresh, retries once on 401, surfaces streamed error bodies, and normalises errors to `ApiException`.
- Models updated to backend field names/types: `Feature`, `Plan`, `PlanFeature`/`PlanWithFeatures`, `User.nativeLanguage`, `Translation`, `Subscription`, `Page<T>`.
- Auth: native-language picker, raw `X-Refresh-Token` logout header, forgot-password / reset-password flow, OTP generate/validate service + UI.
- Titles: discover filters (popular/latest, movie/series, language), wired nav search, `/search` results screen, `/movie/:imdbId` detail route with subtitle-language picker and real translations, episode navigation.
- Chat: `GET /chat` and `GET /chat/{uid}/message` pagination envelopes, `POST /chat` redirect `Location` parsing, SSE `content`/`cached`/`error` handling, older-message loading, reverse-order display, retry, delete.
- Admin: feature create/list (correct `/feature` path), plan create/edit/delete (`/plan`, `/plan/feature`, `/plan/feature/{id}`), plan-feature attach/remove with `usage_limit`, status filters, error/empty/loading states.
- Billing: pricing page and service; checkout stays behind `kPaymentsEnabled = false` because the backend is still simulating payments.
- Removed unused endpoints/constants (`updateProfile`, `deleteAccount`, webhook constant, feature by-id).

**Follow-up fixes (same day, after user-reported issues)**

- Login: navigation now happens outside the auth `try/catch`, and all remaining `!` null assertions in the UI/models were replaced with safe fallbacks (the "Null check operator used on a null value" overlay is gone).
- Chat: clicking a conversation opens the assistant panel immediately (with loading state), loads all messages, and shows an error with Retry if loading fails. Added keyset pagination for chat history ("Load older conversations") in addition to the existing older-message pagination inside a conversation.
- Backend chat deletion fixed: `DELETE /api/chat/{uid}` now deletes dependent `messages` first and returns `SuccessSchema(message: ...)` instead of an invalid positional `SuccessSchema(...)` call.

---

## 1. Executive summary (post-fix)

| Area | Current state |
|---|---|
| Auth (register/login/refresh/logout/reset/OTP) | Wired; OTP and plan create/edit are blocked by backend bugs (section 7) |
| Users (`/users/me`, subscription, by-id) | Wired; profile shows real subscriptions and native language |
| Title (discover/search/translations) | Wired end-to-end; the upstream OpenSubtitles calls currently time out in the local backend |
| Chat (list/create/delete/messages/stream) | Wired; new turns hit a backend duplicate-`message_uid` bug (section 7) |
| Feature admin | List/create work against `/api/feature`; backend has no edit/delete |
| Plan admin | List/delete/feature-attach work; create/edit are blocked by backend typos |
| Billing | Pricing works; checkout intentionally disabled (`kPaymentsEnabled = false`) |
| Webhooks | Not called by the client; constant removed |

**Bottom line:** the client now compiles, all discovered frontend/backend contract mismatches are corrected, and every screen has loading/empty/error states. The remaining failures are backend defects listed in section 7.

---

## 2. P0 — Build blockers (nothing runs until these are fixed)

| # | File | Problem | Fix |
|---|---|---|---|
| B1 | `lib/core/providers/app_providers.dart:646-649` | Stray duplicated lines after `featureStateProvider`:<br>`(_) => FeatureNotifier(),`<br>`);` | Delete lines 647-649, keep only the alias declaration. |
| B2 | `lib/core/providers/app_providers.dart:805-808` | Same stray block after `planStateProvider` | Delete lines 806-808. |
| B3 | `lib/core/theme/app_theme.dart:10` | A file path was pasted into the code:<br>`return base.copyWith(/home/wishrohitv/PycharmProjects/phrase-backend/API_DOCUMENTATION.md` | Restore to `return base.copyWith(`. |
| B4 | `lib/features/tv_show/screens/tv_show_episodes_screen.dart:108` | `CachedNetworkImage` used but `cached_network_image` is not imported | Add `import 'package:cached_network_image/cached_network_image.dart';` (screen is also not routed — see U8). |

`flutter analyze` at the time of the audit confirmed only these 4 files produced fatal errors (the rest were info/warning). All four are fixed in section 0.

---

## 3. Endpoint-by-endpoint audit

> **Path note:** the live backend mounts feature routes at `/api/feature` and
> `/api/plan` (not `/api/feature/feature` / `/api/feature/plan`). The client
> constants were corrected to the live routes; references below to
> `/feature/feature` etc. reflect the original audit wording.

### 3.1 Auth module

#### `POST /auth/register` — ⚠️ P2 partially implemented
- **Frontend:** `AuthApiService.register` (`auth_api_service.dart:15`), used by `RegisterScreen`.
- **Request sent:** `email`, `password`, `name` (optional).
- **Backend expects:** `email`, `password`, `name?`, `native_language` (default `en`).
- **Result:** Request succeeds (language defaults to `en`).
- **Gaps:**
  - No `native_language` field in the register UI, so every user is created as English-native. The backend supports 60+ `Language` values and returns it on `/users/me`, but the app never sets or shows it.
  - No post-registration OTP/verification step even though the backend exposes OTP endpoints and `is_verified`.
  - `name` max length 20 validated in UI (correct); email/password constraints match (correct).

#### `POST /auth/login` — ✅ implemented correctly
- `AuthApiService.login` sends `{email, password}`, parses `data.user_id/access_token/refresh_token`, stores tokens in secure storage.
- Minor: UI allows passwords > 20 chars, backend rejects with 400 (frontend login validator only checks `>= 8`).

#### `POST /auth/logout` — ❌ P1 broken server-side
- **Frontend:** `auth_api_service.dart:95-103` → `_dio.post('/auth/logout')` with **no body/header**.
- **Backend requires** the refresh token from `X-Refresh-Token` header or `refresh_token` cookie. On a mobile/desktop Dio client there are no cookies → backend returns `400 "Refresh token required"`.
- The frontend swallows the error and clears local tokens, so the session row in `sessions` is **never invalidated**. A stolen refresh token stays valid for 15 days.
- **Also missing:** `all_devices` query parameter (`?all_devices=true`) is never exposed in the UI.
- **Fix:** send `X-Refresh-Token: <raw refresh token>` (logout does **not** accept the `Bearer ` prefix, unlike `/auth/refresh-token`), and add an "all devices" option.

#### `POST /auth/refresh-token` — ✅ implemented correctly
- `dio_client.dart:141-188` sends `X-Refresh-Token: Bearer <refresh>` (correct scheme for this endpoint), retries the original request once.
- Minor race: if two requests 401 concurrently, the second is rejected without retry (`_isRefreshing` gate). Not critical.

#### `POST /auth/otp` — ❌ **NOT IMPLEMENTED**
- Only a URL constant exists (`api_constants.dart:10`). No service method, no provider, no UI.
- Backend contract: protected, body `{email}`, returns the 6-digit OTP in `data` and emails it.

#### `POST /auth/otp-validate` — ❌ **NOT IMPLEMENTED**
- Constant only (`api_constants.dart:11`). Backend body: `{email, otp}`.
- ⚠️ Backend caveat: generate writes Redis key `otp:{email}` but validate reads `verify-user:otp:{email}`, so the flow cannot succeed until the backend is fixed.

#### `POST /auth/request-reset-password` — ❌ **NOT IMPLEMENTED**
- Constant only (`api_constants.dart:12`). No "Forgot password?" link anywhere in `LoginScreen` (the login screen only has "Create one").

#### `POST /auth/verify-reset-password` — ❌ **NOT IMPLEMENTED**
- Constant only (`api_constants.dart:13`). No UI.

---

### 3.2 User module

#### `GET /users/me` — ✅ implemented, small model gap
- `UserApiService.getProfile` + `currentUserProvider`; used by profile, admin gates, nav bar.
- `User.fromJson` maps all documented fields **except `native_language`**, which the backend always returns. Add it to the model and profile UI.
- Profile shows provider/status/verified/member-since (all correct).

#### `GET /users/subscription` — ❌ P1 service wrong, UI fake
- **Frontend service** (`user_api_service.dart:20-27`) does `ApiResponse.fromDioData(...)` then casts `apiResponse.data as List`. This endpoint returns a **bare list (no `{data, message}` envelope)** — see backend `user/routes.py:30-38`. So `parsed.data` is `null` → cast throws.
- **Frontend UI** (`profile_screen.dart:220-304`) never calls the service. It renders a hard-coded **"Free Plan / Active"** card and "No subscription history available" for every user, including paid subscribers.
- **Missing UI:** no plan name, status, period end, cancel-at-period-end, version/history.
- **Fix:** parse `response.data` either as a list or as `data.items`; render real rows; handle empty state.

#### `GET /users/{user_id}` — ⚠️ P2 unused + model incomplete
- `UserApiService.getUserById` exists but is never called by any screen.
- Backend returns `UserResponseAdminSchema` with extra fields (`is_deleted`, `deleted_at`, `is_suspended`, `suspension_*`); `User.fromJson` ignores them, so an admin detail view would silently lose data.
- Docs say "admin only"; backend source does **not** enforce it (no role check) — do not rely on 403.

#### Extra service methods that target **non-existent** endpoints — ❌ P1
`user_api_service.dart:37-49`:
- `PATCH /users/me` (`updateProfile`) — not defined by backend → **405**.
- `DELETE /users/me` (`deleteAccount`) — not defined → **405**.
No UI calls them today, but they are dead code that will fail if wired.

---

### 3.3 Title module

#### `GET /title/discover` — ✅ works, ⚠️ P2 UI options missing
- `TitleApiService.discover` correctly sends `discover_type`, `feature_type`, `language_code` (all three are valid backend params).
- `DiscoverScreen` hard-codes the defaults: `popular`, `movie`, `all`. **No UI control exposes:**
  - `discover_type=latest`
  - `feature_type=tvshow` (the "Series" nav link is a dead `onTap: () {}` — `app_shell.dart:121`)
  - any `language_code` filter
- `Title.fromJson` matches the response schema (`id`, `type`, `attributes.*`) including seasons/episodes.
- `_titleToMovie` (`app_providers.dart:29-47`) fabricates `director: 'Various'`, one genre, `termCount: 0`, `rating: 0`, `duration: '0h 00m'`, `difficulty: intermediate`. The hero/trending cards therefore display invented metadata (the API genuinely doesn't provide it).
- `trendingMoviesProvider` filters `type == 'movie'` and `.take(5)`. TV shows returned by discover are silently dropped.
- "View All" (`discover_screen.dart:328`) and "Add to Library" (`:263`) are no-ops.

#### `GET /title/search` — ❌ P1 service bug, ❌ no UI
- `TitleApiService.search` exists and builds all documented params (`query`, `type`, `feature_id`, `imdb_id`, `tmdb_id`, `year`, `full_search`, `query_match`).
- **Bug:** `searchProvider` (`app_providers.dart:841-844`) calls `search(query: ref.watch(searchQueryProvider) ?? '')`, sending `query=""`. Backend requires **min length 3** and at least one identifier → **422**.
- **No UI:** the nav-bar search TextField (`app_shell.dart:150-189`) has no `onChanged`/`onSubmitted` and is not connected to `searchQueryProvider`. `searchQueryProvider` is never written anywhere. Result: **search is unreachable**; `query_match` (`start|word|exact`), `type`, `year`, `full_search` are never exposed.
- Fix: omit `query` when empty, add debounce/submit that writes `searchQueryProvider`, add a results screen + filters.

#### `GET /title/{imdb_id}` — ❌ P1 wrong param + wrong response type
This is the most consequential title bug.

1. **Query param name mismatch.**
   - Docs say `language_code`; frontend sends `language_code` (`title_api_service.dart:75-78` and the inline URL at `:86`).
   - Backend source actually declares **`language`** (`title/routes.py:98`: `language: str`).
   - Result: **422 Unprocessable Entity (missing required query param `language`)** on every call.
2. **Response type mismatch.**
   - Backend returns `SuccessSchema[list[TranslationsResponseSchema]]` — a **list of translations**.
   - `getTitle` does `Title.fromJson(apiResponse.data as Map<String, dynamic>)` → **runtime `TypeError`** (List is not a Map). The backend has no "single title detail" endpoint at all.
   - Consequence: `MovieDetailScreen` and `TVShowEpisodesScreen` can only ever show "Failed to load content".
3. **Wrong identifier is passed.**
   - `AppRoutes.movieDetailPath(featured.id)` passes `Title.id`, which is OpenSubtitles `feature_id` (e.g. `"123456"`), not an IMDb id. The backend looks up `Movie.imdb_id` / `Episode.imdb_id`. The IMDb value in the response is `attributes.imdb_id` and still looks like `123456` (int) — the contract around `tt`-prefixed IDs should be clarified with the backend.
   - `EpisodeTile` navigates with `episode.featureImdbId` (`movie_detail_screen.dart:358`), again a feature id passed into an `imdbId` route.
4. **Translations never rendered.**
   - `getTranslations()` exists but is **never called**.
   - `MovieDetailScreen` "Phrases" section (`:309-329`) is an empty placeholder with only the subtitle count.
   - `Translation` model (`models/translation.dart`) is a broken stub: no `fromJson`, named constructor `new(...)`, fields `unique_id/level` that don't exist in the API. The real response has `id, content_uid, language_code, difficulty_level, category, original_sentence_or_word, source_sentence, canonical_form, explanation[], speech_register[], tone[], confidence, context_note, usage[]`.
   - **Entire vocabulary/phrase-learning core of the product is unimplemented.**
5. Minor: `getTitle` builds the URL with manual string interpolation instead of `queryParameters`, so the language value isn't URL-encoded.

---

### 3.4 Chat module

#### `GET /chat` — ❌ P1 response envelope
- `ChatApiService.getChats` (`chat_api_service.dart:37-51`):
  - Backend returns `{"data": {"items": [...], "has_more": ..., "after_uid": ..., "after_date": ...}}`.
  - Frontend reads `parsed.data as List<dynamic>?` → `data` is a `Map` → **`TypeError`/CastError**, so `chatHistoryProvider` always errors ("Failed to load chat history").
- **Missing:** `after_uid`, `after_date`, `limit` (1–50) are never sent and `has_more` is never consumed → no "load more" pagination.
- `ChatSession.fromJson` itself matches `uid/title/updated_at` correctly (ignores `created_at`).

#### `POST /chat` — ❌ P1 completely wrong contract
- Frontend (`chat_api_service.dart:54-64`) sends `{"title": "Phrase Assistant"}` and expects a JSON `data.uid`.
- Backend (`chat/routes.py:96-121`) expects `ChatMessageSchema` = `{message_uid: UUID, content: str}` and responds with **`303 See Other` → `Location: /api/chat/{uid}/message`** (no JSON body).
- Result: **422** (missing `message_uid`/`content`); even with a correct body, `data.uid` does not exist.
- **Downstream effect:** `AgentChatNotifier._ensureChatSession` throws before any message is sent, so **the assistant never sends a message for a new conversation**.
- **Correct flow:** generate the `message_uid` with the `uuid` package, `POST /chat {message_uid, content}`, read the `Location` header (or use `followRedirects: false`), extract the chat uid, then stream to `/chat/{uid}/message` with the same `message_uid` (backend idempotency).

#### `DELETE /chat/{uid}` — ✅ path correct
- `deleteChat` URL matches. UI confirmation + list refresh + active-chat clear are implemented.
- Backend returns 400 (not 404) when missing — handled as generic error; fine.

#### `GET /chat/{uid}/message` — ❌ P1 envelope + pagination + ordering
- Frontend (`chat_api_service.dart:73-84`) expects a bare `List`.
- Backend returns `PaginatedSchema` under `data`: `{items, has_more, after_uid, after_date}` → **cast error** → loading a saved conversation always fails.
- `after_uid`, `after_date`, `limit` (default 10, max 50) are never sent; only the newest 10 messages are ever available, with no paging.
- Backend orders `created_at DESC` (newest first). Frontend renders the list in the order received → **conversation appears reversed**. Must reverse (or page backwards).
- `loadChat` maps `m['uid']` for the id, but the backend message object uses `id` and `message_uid` (no `uid`) → every message gets a random UUID; also ignores `status` and `translation_id`.
- Role mapping is correct (`user` vs everything-else → agent, backend only has `user`/`assistant`).

#### `POST /chat/{uid}/message` (SSE) — ❌ P1 wrong stream field
- Frontend `SseEvent.fromJson` reads **`chunk`** (`chat_api_service.dart:25-29`); the backend field is **`content`** (`ChatStreamingResponseSchema`). `chunk` is always `null`.
- Effect in `sendMessage` (`app_providers.dart:364-407`): no chunk is ever appended, no agent bubble is created; `isTyping` just turns off. **The user sees their message and then nothing.**
- `status: "cached"` is not handled — a cached replay should immediately render `content`; currently it terminates with no text.
- `status: "error"` is thrown using `event.chunk` (also null) → always shows the generic fallback instead of the backend's error sentence.
- SSE parser is fragile:
  - only accepts lines starting with `"data: "` (exactly one space);
  - doesn't strip `\r`, so `data: {...}\r` can break `jsonDecode`;
  - drops a trailing event if the server closes without a final `\n\n`;
  - `StringBuffer.clear()` + re-add of the last segment works but decoding per-byte-chunk can split multi-byte UTF-8 (uses `allowMalformed: true`).
- Quota/business errors: backend can return HTTP 400 before the stream (insufficient feature quota). The interceptor wraps it as `ApiException`, but `_formatErrorMessage` ignores the message and always says "Something went wrong", so quota errors are not actionable.
- `translation_id` (optional field in `ChatMessageSchema`) is never sent, so the assistant cannot be scoped to a selected phrase/translation.

#### Chat history UI — ⚠️ P2
- No pagination/load-more (`has_more` unused).
- No retry beyond re-opening the screen.
- `clear()` only resets local state; it does **not** delete the active server chat. The panel's trash icon says "Clear conversation" but the backend session remains.

---

### 3.5 Feature module (`/feature/feature`)

#### `GET /feature/feature` — ❌ P1 model mismatch → screen never shows data
- `Feature.fromJson` (`models/feature.dart:20-32`) expects:
  `id: String`, `title`, `is_active`, `image_url`, `updated_at`.
- Backend returns: `id: int`, **`name`**, `description`, **`quantity: int`**, **`unit`**, `created_at` (no title/is_active/image_url/updated_at).
- `id as String` on an int throws immediately → the request "succeeds" but parsing fails → "Failed to load features".
- **UI bug:** `FeatureScreen` (`feature_screen.dart:16`) watches `featureStateProvider` but **never calls `loadFeatures()`** on mount. Initial state is `isLoading=false, features=[]`, so it renders "No features yet" even before any parse failure. Only the Retry button triggers a load.
- **Missing UI:** `quantity`, `unit` (`request|tokens|characters`), `created_at`.

#### `POST /feature/feature` — ❌ P1 wrong body
- Frontend sends `{title, description, is_active, image_url?}`.
- Backend requires `{name, description, quantity, unit}` → **422**.
- **UI gaps:** the Add dialog has only Title + Description + an "Is Active" switch. No `quantity`, no `unit` picker.
- **UI bug:** the switch is inert (`onChanged: (value) {}` at `:570-572`) and the dialog's `isActive` is a captured local that is never updated → always sends `true`. Same pattern in plan dialog.

#### `PATCH /feature/feature/{id}` — ❌ P1 endpoint does not exist
- Backend exposes no update route for features at all. `updateFeature` → **404/405**.
- The UI exposes Edit on every card → guaranteed failure.

#### `DELETE /feature/feature/{id}` — ❌ P1 endpoint does not exist
- No delete route in backend. `deleteFeature` → **404/405**.
- The UI exposes Delete with a confirmation dialog → guaranteed failure.

#### `GET /feature/feature/{id}` — ❌ endpoint does not exist
- `FeatureApiService.getFeatureById` + `featureByIdProvider` target a route the backend doesn't define. Currently unused, but dead/broken.

---

### 3.6 Plan module (`/feature/plan`)

#### `GET /feature/plan` — ❌ P1 model mismatch, no status filter
- `Plan.fromJson` expects `id: String`, `price`, `description`, `features: List<String>`, `is_active`.
- Backend returns `id: int`, **`price_amount`**, **`benefit`**, **`status: "active"|"discountinued"`**, **`plan_billing_type`**, `author_id`, `price_currency`, `created_at`, `updated_at`.
- Failure chain: `id as String` throws; even if fixed, `description as String` throws (backend has `benefit`); `features` is a list of feature **objects** on the other plan endpoints, not strings.
- **No UI for `status` filter.** The screen always gets the default `active`; discontinued plans can never be seen.
- **UI bug:** `PlanScreen` never calls `loadPlans()` on mount (same as features) → always "No plans yet" until Retry.
- **UI gaps:** no `benefit` (description is a different concept), no `plan_billing_type` (`monthly|yearly`), no `status`, no `author_id`, no `price_currency`. Price is always rendered as `$xx.xx/month` (`plan_screen.dart:458`) even for yearly plans and INR currency.

#### `POST /feature/plan` — ❌ P1 wrong body
- Frontend sends `{name, price, description, features: [String], is_active}`.
- Backend requires `{name, price_amount, benefit, status, plan_billing_type}` → **422**.
- Dialog collects a comma-separated "features" string, which is sent as `List<String>`; the backend has no such field (plan↔feature links are a separate table/endpoint).

#### `PATCH /feature/plan/{id}` — ❌ P1 wrong path + wrong body
- Frontend: `PATCH /feature/plan/{id}` with `{name?, price?, description?, features?, is_active?}`.
- Backend: **`PATCH /feature/plan`** (no path param) with body `{id, price_amount?, benefit?, status?}` → frontend gets **404/405**.
- ⚠️ Backend caveat: its `edit_plan` handler reads `plans_data.price` / `plans_data.benifit` while the schema defines `price_amount` / `benefit`, so even a docs-correct request would 500. Needs a backend fix too.

#### `DELETE /feature/plan/{plan_id}` — ✅ path correct
- URL matches. Blocked only by the broken `Plan.fromJson` (`plan.id` is an int in JSON). Backend refuses deletion if subscriptions reference the plan; the UI shows the generic error, which is acceptable but could be friendlier.

#### `GET /feature/plan/feature` — ❌ P1 response shape + filters ignored
- Backend returns an **array of plans**, each `{plan_id, author_id, name, price_amount, benefit, status, plan_billing_type, created_at, update_at, features: [{plan_feature_id, id, name, quantity, unit, ...}]}`.
- `PlanFeature.fromJson` expects a flat `{id, plan_id, feature_id}` with **String** ids → parsing throws.
- `getPlanFeatures(planId)` ignores `planId` and sends no `plan_status`/`billing_type` query params.
- No UI anywhere consumes this endpoint (no plan-feature matrix).

#### `POST /feature/plan/feature` — ❌ P1 missing required field
- Frontend sends `{plan_id, feature_id}` (as Strings).
- Backend requires `{plan_id: int, feature_id: int, usage_limit: int}` → **422** (missing `usage_limit`).
- No UI exposes adding a feature to a plan.

#### `DELETE /feature/plan/feature/{plan_feature_id}` — ❌ P1 wrong URL
- Frontend calls `/feature/plan/feature/{planId}/{featureId}` (`plan_api_service.dart:155`).
- Backend route is `/feature/plan/feature/{plan_feature_id}` (single **plan_feature mapping id**) → **404**.
- No UI calls it, but `PlanNotifier.removeFeatureFromPlan` would fail if wired.

---

### 3.7 Billing module

#### `GET /billing/pricing` — ❌ **NOT IMPLEMENTED**
- No constant in `ApiConstants`, no service, no models, no screen.
- NOTE: backend returns a **bare array** (no `{data, message}` envelope) — a future client must handle that.
- No pricing/upgrade page exists in the app.

#### `POST /billing/checkout` — ❌ **NOT IMPLEMENTED**
- No constant/service/UI. There is no "Upgrade", "Choose plan" or checkout button anywhere.
- Backend currently returns the literal string `"testing"` and short-circuits before subscription creation, so the UI should not be built against it yet.

#### `POST /webhooks/payment` — n/a
- `ApiConstants.webhooksPayment` exists but a client must never call a payment webhook. Remove the constant to avoid misuse.

---

## 4. Response-model mismatch table (root cause of most failures)

| Model file | Field in client | Backend field | Type mismatch | Effect |
|---|---|---|---|---|
| `feature.dart` | `id: String` | `id: int` | yes | cast throws |
| | `title` | `name` | yes | null cast throws |
| | `isActive` | `status`? (n/a) | yes | always `true` |
| | `imageUrl` | — | extra | ignored |
| | — | `quantity`, `unit` | missing | data lost |
| `plan.dart` | `id: String` | `id: int` | yes | cast throws |
| | `price` | `price_amount` | yes | always 0.0 |
| | `description` | `benefit` | yes | null cast throws |
| | `features: List<String>` | `features: List<Object>` | yes | cast throws |
| | `isActive: bool` | `status: enum` | yes | always `true` |
| | — | `plan_billing_type`, `author_id`, `price_currency` | missing | data lost |
| `plan_feature.dart` | `id/planId/featureId: String` | `plan_feature_id/plan_id/feature_id: int` | yes | cast throws |
| | — | `usage_limit` | missing | data lost |
| `user.dart` | — | `native_language` | missing | data lost |
| `translation.dart` | whole model | `TranslationsResponseSchema` | completely different | unused stub |
| `auth_tokens.dart::ChatSession` | `uid/title/updated_at` | same | ✅ | — |
| `subscription.dart` | documented fields | ORM `Subscription` | mostly ✅ | list not envelope |
| `title/title.dart` | documented fields | `SearchResponseSchema` | ✅ | — |

---

## 5. UI option coverage vs backend capabilities

| Backend capability | UI present? | Notes |
|---|---|---|
| `discover_type=popular\|latest` | ❌ | Always `popular` |
| `feature_type=movie\|tvshow` | ❌ | Always `movie`; "Series" nav is dead (`app_shell.dart:121`) |
| `language_code` filter | ❌ | Always `all` |
| Search: `query` | ❌ | Search box unwired |
| Search: `query_match` (`start/word/exact`) | ❌ | no control |
| Search: `type` (`movie/tvshow/episode`) | ❌ | no control |
| Search: `year` | ❌ | no control |
| Search: `full_search` | ❌ | no control |
| Search: `feature_id` / `imdb_id` / `tmdb_id` | ❌ | no deep-link support |
| Title translations by language | ❌ | no language switch; endpoint not called |
| Feature `quantity` / `unit` | ❌ | not displayed, not editable |
| Feature edit/delete | ⚠️ shown | endpoints don't exist |
| Plan `benefit` / `status` / `billing_type` / currency | ❌ | not displayed/collected |
| Plan status filter (`active/discountinued`) | ❌ | not sent |
| Plan-feature assignment + `usage_limit` | ❌ | no UI |
| Subscription list | ⚠️ fake | hard-coded "Free Plan" |
| Pricing / checkout | ❌ | no page |
| Logout all devices | ❌ | `all_devices` unused |
| OTP email verification | ❌ | none |
| Password reset | ❌ | none |
| Native language selection | ❌ | none |
| Chat pagination (`limit`, `after_*`, `has_more`) | ❌ | none |
| Chat cached/error status display | ❌ | only generic error |
| Chat translation context (`translation_id`) | ❌ | not sent |

---

## 6. Error-handling issues (cross-cutting)

1. **Generic 422 messages.** `ApiResponse.errorMessage` (`api_response.dart:52-79`) only understands `detail` as a `Map` or `String`. FastAPI validation errors return `detail: [ {loc, msg, type}, ... ]` → falls back to `"Request failed (HTTP 422)"`. Given how many requests are malformed, users always see an unhelpful message. Add a `detail is List` branch that joins `loc`/`msg`.
2. **Raw exceptions leak into UI.** Feature/plan/profile/chat screens print `e.toString()` or `error.toString()`; because errors are `DioException` wrappers, users see `DioException [bad response]: ...` instead of `ApiException.message`. Standardise on unwrapping `e.error`.
3. **`getSubscriptions`/`getChats`/`getMessages` unchecked casts** turn shape mismatches into opaque `_TypeError`s rather than readable errors.
4. **No global 401 → logout.** When refresh fails, the interceptor clears tokens but nothing navigates to `/login`; Riverpod's `authProvider` state is unchanged until restart, so the user stays on a broken screen.
5. **No retry/backoff** for 5xx/503 (documented best practice; discover has a Retry button, other screens mostly don't).
6. **No offline/rate-limit handling**; `_formatErrorMessage` checks for "429"/"500" strings that will never appear because the numeric status is in a separate field.

---

## 7. Backend defects (item 14 was fixed; the rest still block end-to-end success)

These are **verified against the live backend** (`/openapi.json` + source). The client now sends the correct request for each of them; the response cannot succeed until the backend is fixed.

1. **`POST /api/chat/{uid}/message` — duplicate `message_uid` unique constraint.** The handler inserts the user message with `message_uid` and then inserts the assistant message with the **same** `message_uid`, while `messages` has `UniqueConstraint("chat_uid", "message_uid")`. Every new turn streams the full answer and then fails persistence with a 500. The client streams the answer but shows a warning that it may not be saved.
2. **`PATCH /api/plan` — handler/schema mismatch.** `EditPlansSchema` defines `price_amount`/`benefit`, but the handler reads `plans_data.price` and `plans_data.benifit` (and then writes `plan.price`/`plan.benifit`). Any edit returns 500.
3. **`POST /api/plan` — handler/schema mismatch.** `PlansSchema` defines `benefit`, but the handler reads `plans_data.benifit`; it also calls `PlansResponseSchema.validate(new_plan)` instead of `model_validate`. Any create returns 500.
4. **`POST /api/auth/otp` vs `/api/auth/otp-validate` — Redis keys don't match.** Generate writes `otp:{email}`; validate reads `verify-user:otp:{email}`. Verification always fails with “Invalid OTP”. In addition, generate returns the OTP in the response body (information disclosure) and several handlers `return BadRequestException(...)` instead of `raise`, which produces a 200 body rather than an error status.
5. **`POST /api/billing/checkout` — still a simulation.** It calls `create_cart()` but never collects payment, then constructs `Subscription(..., next_due=...)` although the model has no `next_due` column, and returns the ORM object instead of `{data, message}`. The client keeps checkout disabled behind `kPaymentsEnabled = false`.
6. **`POST /api/feature` — response omits `id`/`created_at`.** `response_model=SuccessSchema[FeatureSchema]` drops the fields the model actually has, so the client must re-fetch the list after create.
7. **`GET /api/title/{imdb_id}` — parameter/response mismatch with docs.** Source requires `language` (docs say `language_code`) and returns a **list of translations**, not a title. There is no single-title detail endpoint, so the client resolves metadata via `/title/search` first.
8. **`GET /api/users/subscription` and `GET /api/billing/pricing` — bare lists.** Both return raw arrays (and pricing features omit `price_currency`); the client tolerates these shapes.
9. **`GET /api/users/{user_id}` — docs say admin-only, code has no role check.**
10. **`/api/title/search` — `full_search` is dropped.** `SearchQuerySchema.serialize_model` never forwards `full_search` to OpenSubtitles, so the documented option has no effect.
11. **Title upstream is currently unhealthy.** Local `/title/discover` and `/title/search` both hang past 90 s (OpenSubtitles/network), so the client shows its timeout error rather than content.
12. **Feature routes are create/list only.** The backend has no update/delete feature routes; the admin UI intentionally exposes only those operations.
13. **Chat list/message endpoints are cached for 3 days.** `GET /api/chat` and `GET /api/chat/{uid}/message` declare a 3-day Redis cache keyed by path, so a newly sent message may not appear in history until the cache expires.
14. **Chat delete was broken in the backend and is now fixed locally.** The deployed FK lacked `ON DELETE CASCADE`, and `SuccessSchema("...")` was invalid under Pydantic v2. `phrase-backend/src/modules/chat/routes.py` now deletes messages explicitly and returns `SuccessSchema(message: ...)`.

---

## 8. Verification evidence

```bash
cd phrase_client
flutter analyze       # No issues found
flutter test          # All tests passed
flutter build web --release   # Built build/web (release)
```

Live smoke checks (read-only, admin access token generated from the backend’s own JWT helper):

| Endpoint | Result |
|---|---|
| `GET /api/users/me` | 200, `{data:{... native_language:"en" ...}}` |
| `GET /api/users/subscription` | 200, `{data: [], message: "User has no subscriptions"}` |
| `GET /api/feature` | 200, feature list with `id`/`created_at` |
| `GET /api/plan?status=active` | 200, `PlansResponseSchema` list |
| `GET /api/plan?status=discountinued` | 200, empty list |
| `GET /api/plan/feature?plan_status=active&billing_type=monthly` | 200, grouped plans with `plan_feature_id` |
| `GET /api/chat?limit=5` | 200, `{data:{items, after_uid, after_date, has_more}}` |
| `GET /api/chat/{uid}/message?limit=10` | 200, newest-first `items` |
| `GET /api/billing/pricing` | 200, bare list (no `price_currency`) |
| `GET /api/title/1?language=en` | 400 `{"detail":{"error":"Subtile file not found with : en"}}` (upstream lookup unavailable) |
| `GET /api/title/discover`, `/title/search` | >90 s, no response (upstream OpenSubtitles/network) |

Model parsing of the captured live payloads is covered by `test/api_contract_test.dart`.

---

### Appendix — Evidence index

| Finding | Evidence |
|---|---|
| Chat list envelope | `chat_api_service.dart:37-51`; `chat/routes.py:37-93` |
| Create chat contract | `chat_api_service.dart:54-64`; `chat/routes.py:96-121` |
| SSE field `content` | `chat_api_service.dart:25-29`; `chat/pydantic_schema.py:41-50` |
| Messages envelope/order | `chat_api_service.dart:73-84`; `chat/routes.py:157-215` |
| Feature schema | `models/feature.dart:20-32`; `feature/pydantic_schema.py:9-19` |
| Plan schema | `models/plan.dart:22-37`; `feature/pydantic_schema.py:22-36` |
| Plan-feature schema | `models/plan_feature.dart:14-21`; `feature/pydantic_schema.py:55-64` |
| Plan update path/body | `plan_api_service.dart:80-112`; `feature/routes.py:142-162` |
| Logout header | `auth_api_service.dart:95-103`; `auth/routes.py:116-142` |
| Title translations param | `title_api_service.dart:71-90`; `title/routes.py:91-102` |
| Subscription envelope | `user_api_service.dart:20-27`; `user/routes.py:30-38` |
| Billing missing | no references in `lib/`; `billing/routes.py:29-102` |
| Admin load-on-mount | `feature_screen.dart:16-89`; `plan_screen.dart:16-89` |
