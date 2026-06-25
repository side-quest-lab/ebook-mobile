# API Coverage Report

Full audit of every mobile `*_api.dart`, `*_repository_impl.dart`, entity `fromJson`/`toJson`, and every screen in `lib/features/*/presentation/screens/`, cross-referenced against `BACKEND_PLAN.md`.

**Method:** 42-row endpoint matrix (mobile vs backend), entity field diff against the corresponding DB schema, and per-screen audit for data the UI displays that isn't in an entity, plus every button/gesture that has no backing API call.

**TL;DR:**

- Endpoint coverage: **42/43 (97.7%)** — only `POST /api/users/avatar` is missing from the plan.
- **9 new backend endpoints** needed (6 HIGH, 1 MEDIUM, 2 LOW).
- **4 existing endpoints** need response enrichment (joins/aggregations) for screens to work.
- **4 response shape clarifications** needed from the backend team.
- **5 backend data-model decisions** unresolved (no `chapters` table in plan, achievement join shape, etc.).
- **4 mobile bugs** to fix in existing code (2 already fixed in this session).
- **7 mobile UI elements** to wire or hide (button/gesture calls no endpoint).
- **6 new mobile screens/forms** to build (change password, delete account, forgot password, social sign-in, edit/delete goal, avatar picker).

---

## Part A — Mobile-side gaps (changes in this repo)

### A1. Mobile bugs in existing endpoint payloads/parsers

| #   | Issue                                                                 | File                                                                      | Fix                                                                                          |
| --- | --------------------------------------------------------------------- | ------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| 1   | `register` payload sends snake_case `first_name`/`last_name`         | lib/features/auth/data/auth_repository_impl.dart:37-42                   | Already fixed in this session                                                                |
| 2   | `User.fromJson` reads snake_case `first_name`/`last_name`            | lib/features/auth/domain/entities/user.dart:30-31                         | Already fixed in this session                                                                |
| 3   | `refresh()` payload sends `refresh_token` (snake)                     | lib/features/auth/data/auth_repository_impl.dart:53                      | Change to `refreshToken` (camelCase, per AGENTS.md)                                          |
| 4   | `logout()` payload sends `refresh_token` (snake)                      | lib/features/auth/data/auth_repository_impl.dart:72                      | Change to `refreshToken`                                                                     |
| 5   | PATCH `/api/users/profile` sends `favoriteGenres` as comma-joined string | lib/features/profile/data/profile_api.dart:32-33                      | Send as `List<String>`, not `.join(',')`                                                     |
| 6   | `removeFromLibrary` sends `shelfType` as query param on DELETE       | lib/features/library/data/library_api.dart:60                            | Backend plan doesn't specify — confirm with backend (could be body param instead)            |

### A2. Missing mobile endpoint wrappers (backend already has these)

None. All 42 plan endpoints are wired on the mobile side.

The only endpoint in the plan with no mobile method is `POST /api/users/avatar` (see B1 #1 — backend hasn't built it either).

### A3. UI buttons that don't call existing endpoints

| #   | UI element                                      | Currently          | Should call                                                                                | File:line                                                                       |
| --- | ----------------------------------------------- | ------------------ | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------- |
| 1   | "Borrow" button on book detail                  | SnackBar "Coming soon" | `showBorrowConfirmSheet(...)` → `createBorrowProvider` (already exists)                | lib/features/books/presentation/screens/book_detail_screen.dart:258-265        |
| 2   | Audio player                                    | Never saves progress | `upsertReadingProgressProvider` with `currentChapter` (already exists)                 | lib/features/reader/presentation/screens/audio_player_screen.dart               |
| 3   | "View All" Reading Goals                        | Non-clickable Padding | `context.push(AppRoutes.goals)`                                                       | lib/features/stats/presentation/screens/stats_screen.dart:95-101                |
| 4   | Notification tap (non-book/non-borrow)          | `break` (no-op)    | Extend switch for `achievement`/`goal`/`review` actionTypes                                | lib/features/notifications/presentation/screens/notifications_screen.dart:42-46 |
| 5   | "Forgot password?" button                       | SnackBar placeholder | Hide until B1 #3/#4 ship, OR no-op is acceptable                                       | lib/features/auth/presentation/screens/login_screen.dart:155-161                |
| 6   | Google/Apple buttons                            | `onTap: () {}` no-op | Hide until B1 #5 ships, OR no-op is acceptable                                            | lib/features/auth/presentation/screens/login_screen.dart:186-200               |
| 7   | Profile avatar (no picker UI)                   | Displays current avatar, can't change | Add image picker → `ProfileApi.uploadAvatar()` (B1 #1)                    | lib/features/profile/presentation/screens/profile_screen.dart:120, edit_profile_screen.dart |

### A4. New mobile screens/forms needed

| #   | Affordance                       | What's needed                                       | Related backend endpoint (B-side)         |
| --- | -------------------------------- | --------------------------------------------------- | ------------------------------------------ |
| 1   | Change password UI               | Add form + provider                                 | Needs B1 #3 (`POST /api/auth/change-password`) |
| 2   | Delete account UI                | Add confirmation flow + provider                    | Needs B1 #4 (`DELETE /api/auth/account`)  |
| 3   | Edit/delete individual goal      | Add swipe/long-press on goal card                   | Needs B1 #6 (`DELETE /api/users/goals/{id}`) |
| 4   | Mark review as helpful           | Add thumbs-up button                                | Needs B1 #7 (LOW)                          |
| 5   | Forgot password flow             | Multi-step screen                                   | Needs B1 #2 + #3                           |
| 6   | Social sign-in wiring            | Platform SDK + OAuth callback handling              | Needs B1 #5                                |

### A5. Response shapes mobile expects (must match what backend returns)

| #   | Endpoint                          | Field the mobile expects                                                       | Mobile source                                                              | Backend must                                                                              |
| --- | --------------------------------- | ------------------------------------------------------------------------------ | -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| 1   | `GET /api/users/achievements`     | `unlocked` (bool) + `unlockedAt` (string) merged with catalog                  | lib/features/stats/domain/entities/achievement.dart:21-22                  | `LEFT JOIN achievements` ⨝ `user_achievements`                                           |
| 2   | `GET /api/users/library`          | `title`, `author`, `coverUrl` denormalized per item                            | lib/features/library/domain/entities/user_library_item.dart:40-42          | `JOIN books` to enrich                                                                   |
| 3   | `GET /api/users/continue-reading` | `title`, `author`, `coverUrl`, `description`, `totalPages` denormalized        | lib/features/library/domain/entities/continue_reading_item.dart:46-53      | `JOIN books` to enrich                                                                   |
| 4   | `GET /api/borrows/limits`         | `currentPhysicalBorrows`, `currentDigitalBorrows`, `currentTotalBorrows` counts | lib/features/borrow/domain/entities/borrow_limits.dart:58-62              | Aggregate from `borrows` table where `status='active'`                                   |
| 5   | `GET /api/auth/me`                | `tier` (string)                                                                | lib/features/auth/domain/entities/user.dart:34                             | Include current membership tier                                                          |
| 6   | `GET /api/books/{id}/chapters`    | `id`, `title`, `durationSeconds`, `audioKey` per chapter                        | lib/features/reader/domain/entities/chapter.dart:24-28                     | TBD — no `chapters` table in plan (see B3 #1)                                            |
| 7   | Auth responses (login/refresh)    | One of `access_token`/`refresh_token` snake_case OR `accessToken`/`refreshToken` camelCase | lib/features/auth/domain/entities/auth_session.dart:25-29        | TBD — confirm casing after Spring envelope wraps Keycloak (see B2 #1)                    |

### A6. UX polish (raw ISO strings in UI)

| #   | Screen                                          | Field              | Action                |
| --- | ----------------------------------------------- | ------------------ | --------------------- |
| 1   | continue_reading_screen.dart:191-200            | `lastReadAt`       | Format with `intl`    |
| 2   | notifications_screen.dart:319                   | `createdAt`        | Format with `intl`    |
| 3   | book_reviews_screen.dart:191-196                | `createdAt`        | Format with `intl`    |
| 4   | goals_screen.dart:132-137                       | `periodStart`/`periodEnd` | Format with `intl` |

---

## Part B — Backend-side gaps (changes in `ebook-backend`)

### B1. Missing endpoints (in BACKEND_PLAN.md but not yet built, OR not in plan at all)

| #   | Method | Path                                       | Auth            | Description                                       | Severity | Needed by mobile     |
| --- | ------ | ------------------------------------------ | --------------- | ------------------------------------------------- | -------- | -------------------- |
| 1   | POST   | `/api/users/avatar`                        | JWT (multipart) | Upload avatar image → S3                         | HIGH     | A3 #7 (avatar picker) |
| 2   | POST   | `/api/auth/forgot-password`                | Public          | Send password-reset email                        | HIGH     | A4 #5                |
| 3   | POST   | `/api/auth/change-password`                | JWT             | Change password while logged in                  | HIGH     | A4 #1                |
| 4   | POST   | `/api/auth/reset-password`                 | Public (token)  | Reset password via emailed token                 | HIGH     | A4 #5                |
| 5   | POST   | `/api/auth/oauth/{provider}`               | Public          | Exchange OAuth code/token for app session         | HIGH     | A4 #6                |
| 6   | DELETE | `/api/auth/account` (or `/api/users/profile`) | JWT          | Delete user account                               | HIGH     | A4 #2                |
| 7   | DELETE | `/api/users/goals/{id}`                    | JWT             | Delete a reading goal                             | MEDIUM   | A4 #3                |
| 8   | POST   | `/api/books/{id}/reviews/{reviewId}/helpful` | JWT           | Mark a review as helpful                          | LOW      | A4 #4                |
| 9   | GET    | `/api/notifications/unread-count`          | JWT             | Return just the unread count                      | LOW      | Optional — A-side currently derives client-side |

### B2. Backend response shape clarifications (existing endpoints)

| #   | Endpoint                             | Question for backend team                                                                       | Mobile impact                                                                |
| --- | ------------------------------------ | ----------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| 1   | Auth endpoints (`/login`, `/refresh`) | Does the Spring envelope preserve OIDC snake_case (`access_token`, `refresh_token`, `token_type`, `expires_in`, `refresh_expires_in`) or remap to camelCase? | A5 #7 — if camelCase, `AuthSession.fromJson` is broken                       |
| 2   | `/api/auth/me`                       | Does it return `tier`? (User entity reads `json['tier']`)                                       | A5 #5                                                                       |
| 3   | `PATCH /api/users/profile`           | Does it accept `favoriteGenres` as `List<String>`? Currently mobile sends comma-joined string (A1 #5 — will fix to array) | A1 #5                                                                       |
| 4   | `DELETE /api/users/library/{bookId}` | Does the `shelfType` go in query string, body, or header?                                      | A1 #6                                                                       |

### B3. Backend data model decisions (no clear source in plan)

| #   | Topic                              | Question                                                                                            | Mobile impact                                                  |
| --- | ---------------------------------- | --------------------------------------------------------------------------------------------------- | -------------------------------------------------------------- |
| 1   | Chapters                           | No `chapters` table in the plan. Where does `GET /api/books/{id}/chapters` get its data from? S3 key listing? New `chapters` table? What are the field names? | A5 #6 — audio player has no chapters without it                |
| 2   | Achievement join                   | Is `GET /api/users/achievements` a merged view (catalog + per-user unlock) or two separate calls?    | A5 #1 — currently expects merged view                          |
| 3   | Library denormalization            | Will `/api/users/library` response include book `title`/`author`/`coverUrl`?                        | A5 #2                                                          |
| 4   | Continue-reading denormalization   | Will `/api/users/continue-reading` response include book `title`/`author`/`coverUrl`/`description`/`totalPages`? | A5 #3                                              |
| 5   | Borrow limits current counts       | Will `/api/borrows/limits` response include `currentPhysicalBorrows`/`currentDigitalBorrows`/`currentTotalBorrows`? | A5 #4                                                          |

### B4. Backend: missing from plan (not in BACKEND_PLAN.md at all)

| #   | Method | Path                                       | Auth  | Description                            | Severity | Needed by mobile |
| --- | ------ | ------------------------------------------ | ----- | -------------------------------------- | -------- | ---------------- |
| 1   | POST   | `/api/auth/change-password`                | JWT   | Change password while logged in        | HIGH     | A4 #1            |
| 2   | POST   | `/api/auth/forgot-password`                | Public | Request password reset email           | HIGH     | A4 #5            |
| 3   | POST   | `/api/auth/reset-password`                 | Public (token) | Confirm password reset        | HIGH     | A4 #5            |
| 4   | POST   | `/api/auth/oauth/{provider}`               | Public | OAuth code/token exchange              | HIGH     | A4 #6            |
| 5   | DELETE | `/api/auth/account` (or `/api/users/profile`) | JWT | Delete account                         | HIGH     | A4 #2            |
| 6   | DELETE | `/api/users/goals/{id}`                    | JWT   | Delete a reading goal                  | MEDIUM   | A4 #3            |

Note: `POST /api/users/avatar` IS in BACKEND_PLAN.md §"User Library & Profile" (line 194) — but it hasn't been built yet, so it's listed in B1 #1, not B4.

---

## Part C — Cross-cutting (both sides need to agree)

| #   | Item                                       | Mobile side                                                              | Backend side                                                                              |
| --- | ------------------------------------------ | ------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------- |
| 1   | Auth response casing                       | `AuthSession.fromJson` reads snake_case OIDC                              | Confirm Spring envelope preserves vs remaps                                               |
| 2   | Achievement shape                          | Entity expects merged `{...catalog, unlocked, unlockedAt}`               | Decide: merged view vs two calls                                                          |
| 3   | Library denormalization                    | `UserLibraryItem.fromJson` reads `title`/`author`/`coverUrl`              | `JOIN books` in `/api/users/library`                                                      |
| 4   | Continue-reading denormalization           | `ContinueReadingItem.fromJson` reads `title`/`author`/`coverUrl`/`totalPages` | `JOIN books` in `/api/users/continue-reading`                                          |
| 5   | Borrow limits current counts               | `BorrowLimits.fromJson` reads `currentPhysicalBorrows` etc.              | Aggregate `borrows WHERE status='active'` in `/api/borrows/limits`                        |
| 6   | Chapter data source                        | `Chapter.fromJson` reads `id`/`title`/`durationSeconds`/`audioKey`       | Decide where chapters live (S3 listing? new table?)                                       |
| 7   | `tier` on `/me`                            | `User.fromJson` reads `tier`                                             | Include in `/api/auth/me` response                                                        |
| 8   | `favoriteGenres` PATCH shape               | Send as `List<String>` (after A1 #5 fix)                                 | Accept `List<String>` in `PATCH /api/users/profile`                                       |
| 9   | `shelfType` on DELETE library              | Send as query param                                                      | Accept as query param (or agree on alternative)                                           |
| 10  | `refreshToken` casing on `POST /api/auth/refresh` | Send as camelCase (after A1 #3 fix)                                | Accept camelCase payload                                                                  |

---

## Part D — Quick summary counts

### Mobile changes (this repo)

- 4 existing code bugs to fix (A1 #3-6)
- 7 UI elements to wire or hide (A3)
- 6 new screens/forms to build (A4)
- 7 response shapes to confirm or align with (A5)
- 4 raw-timestamp formatting tweaks (A6)

### Backend changes (ebook-backend)

- 9 new endpoints to build (B1)
- 4 response shape clarifications (B2)
- 5 data model decisions (B3)
- 6 endpoints to add to BACKEND_PLAN.md (B4 — these are needed but undocumented)

### Already done in this session

- A1 #1, A1 #2 (User entity + register payload camelCase fixes)

### Blockers (without these, screens look broken in production)

- B3 #2 (achievement merged view)
- B3 #3 (library denormalization)
- B3 #4 (continue-reading denormalization)
- B3 #5 (borrow limits current counts)

---

## Part E — Recommended priority

### Phase 1 (ship-blockers for production)

1. Backend: enrich `/api/users/library`, `/api/users/continue-reading`, `/api/borrows/limits`, `/api/users/achievements` responses (B3 #2-5) — without these, screens look empty/broken.
2. Mobile: fix PATCH `favoriteGenres` and snake_case `refresh_token` (A1 #3-5).

### Phase 2 (auth/profile completeness)

3. Backend: add `POST /api/users/avatar` and `POST /api/auth/change-password` (and `/forgot-password` + `/reset-password`).
4. Mobile: wire avatar picker + change password UI.

### Phase 3 (UX polish)

5. Mobile: wire "Borrow" button + audio progress save (A3 #1-2).
6. Backend: add `DELETE /api/users/goals/{id}` (B1 #6).
7. Both: define `Chapter` data source and field names (B3 #1).

---

## Appendix — Full endpoint matrix (42 endpoints)

| #   | Method | Path                                | Mobile?                                                              | Backend plan?       |
| --- | ------ | ----------------------------------- | -------------------------------------------------------------------- | ------------------- |
| 1   | POST   | `/api/auth/login`                   | auth_repository_impl.dart:17                                         | OK                  |
| 2   | POST   | `/api/auth/register`                | auth_repository_impl.dart:28                                         | OK                  |
| 3   | POST   | `/api/auth/refresh`                 | auth_repository_impl.dart:49                                         | OK                  |
| 4   | POST   | `/api/auth/logout`                  | auth_repository_impl.dart:68                                         | OK                  |
| 5   | GET    | `/api/auth/me`                      | auth_repository_impl.dart:60                                         | OK                  |
| 6   | GET    | `/api/books`                        | books_api.dart:14                                                    | OK                  |
| 7   | GET    | `/api/books/featured`               | books_api.dart:47                                                    | OK                  |
| 8   | GET    | `/api/books/trending`               | books_api.dart:68                                                    | OK                  |
| 9   | GET    | `/api/books/search`                 | books_api.dart:89                                                    | OK                  |
| 10  | GET    | `/api/books/{id}`                   | books_api.dart:120                                                   | OK                  |
| 11  | GET    | `/api/books/{id}/similar`           | books_api.dart:128                                                   | OK                  |
| 12  | GET    | `/api/books/{id}/reviews`           | books_api.dart:150                                                   | OK                  |
| 13  | POST   | `/api/books/{id}/reviews`           | books_api.dart:180                                                   | OK                  |
| 14  | GET    | `/api/books/{id}/summary`           | books_api.dart:172                                                   | OK                  |
| 15  | GET    | `/api/categories`                   | categories_api.dart:11                                               | OK                  |
| 16  | GET    | `/api/banners`                      | banners_api.dart:11                                                  | OK                  |
| 17  | GET    | `/api/users/profile`                | profile_api.dart:11                                                  | OK                  |
| 18  | PATCH  | `/api/users/profile`                | profile_api.dart:19                                                  | OK                  |
| 19  | POST   | `/api/users/avatar`                 | MISSING                                                              | BACKEND_PLAN.md:194 |
| 20  | GET    | `/api/users/library`                | library_api.dart:12                                                  | OK                  |
| 21  | POST   | `/api/users/library/{bookId}`       | library_api.dart:39                                                  | OK                  |
| 22  | DELETE | `/api/users/library/{bookId}`       | library_api.dart:53                                                  | OK                  |
| 23  | GET    | `/api/users/continue-reading`       | library_api.dart:85                                                  | OK                  |
| 24  | POST   | `/api/users/reading-progress`       | library_api.dart:66                                                  | OK                  |
| 25  | GET    | `/api/users/stats`                  | stats_api.dart:13                                                    | OK                  |
| 26  | POST   | `/api/users/stats`                  | stats_api.dart:31                                                    | OK                  |
| 27  | GET    | `/api/users/achievements`           | stats_api.dart:48                                                    | OK                  |
| 28  | GET    | `/api/users/goals`                  | stats_api.dart:63                                                    | OK                  |
| 29  | POST   | `/api/users/goals`                  | stats_api.dart:78                                                    | OK                  |
| 30  | GET    | `/api/borrows/limits`               | borrow_api.dart:12                                                   | OK                  |
| 31  | GET    | `/api/borrows/active`               | borrow_api.dart:20                                                   | OK                  |
| 32  | GET    | `/api/borrows`                      | borrow_api.dart:35                                                   | OK                  |
| 33  | POST   | `/api/borrows`                      | borrow_api.dart:62                                                   | OK                  |
| 34  | POST   | `/api/borrows/{id}/return`          | borrow_api.dart:79                                                   | OK                  |
| 35  | POST   | `/api/borrows/{id}/renew`           | borrow_api.dart:87                                                   | OK                  |
| 36  | POST   | `/api/books/scan`                   | scan_api.dart:11                                                     | OK                  |
| 37  | GET    | `/api/notifications`                | notifications_api.dart:11                                            | OK                  |
| 38  | PATCH  | `/api/notifications/{id}/read`      | notifications_api.dart:38                                            | OK                  |
| 39  | POST   | `/api/notifications/read-all`       | notifications_api.dart:46                                            | OK                  |
| 40  | DELETE | `/api/notifications/{id}`           | notifications_api.dart:53                                            | OK                  |
| 41  | GET    | `/api/books/{id}/pdf`               | reader_api.dart:12                                                   | OK                  |
| 42  | GET    | `/api/books/{id}/chapters`          | reader_api.dart:20                                                   | OK                  |
| 43  | GET    | `/api/books/{id}/audio/{chapterId}` | reader_api.dart:35                                                   | OK                  |
