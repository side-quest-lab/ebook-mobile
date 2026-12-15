---
version: alpha
name: E-Library
description: A warm, cover-led mobile library for discovering, borrowing, reading, and listening.
colors:
  primary: "#31573F"
  primary-pressed: "#254331"
  on-primary: "#FFFFFF"
  canvas: "#F7F3EB"
  surface: "#FFFCF6"
  inset: "#EEE9DE"
  sage: "#DFE8DA"
  line: "#D8D1C5"
  control-line: "#837A6D"
  ink: "#242A23"
  muted: "#595E53"
  warning: "#854811"
  warning-surface: "#F8E9D4"
  error: "#982F32"
  error-surface: "#F8E5E3"
typography:
  display:
    fontFamily: Inter
    fontSize: 34px
    fontWeight: 750
    lineHeight: 1.12
    letterSpacing: -0.025em
  headline:
    fontFamily: Inter
    fontSize: 30px
    fontWeight: 700
    lineHeight: 1.13
    letterSpacing: -0.025em
  title:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: 700
    lineHeight: 1.3
  card-title:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: 700
    lineHeight: 1.3
  body:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: 700
    lineHeight: 1.35
  metadata:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: 500
    lineHeight: 1.4
  caption:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: 600
    lineHeight: 1.4
rounded:
  cover: 8px
  control: 14px
  card: 20px
  feature: 24px
  pill: 999px
spacing:
  xs: 4px
  sm: 8px
  gap: 12px
  md: 16px
  gutter: 20px
  section: 24px
  lg: 32px
  touch: 48px
  navigation: 64px
motion:
  press:
    duration: 120ms
    timingFunction: ease-out
  screen:
    duration: 300ms
  sheet:
    duration: 220ms
    timingFunction: ease-out
components:
  screen:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    padding: "{spacing.gutter}"
  feature:
    backgroundColor: "{colors.sage}"
    textColor: "{colors.ink}"
    typography: "{typography.display}"
    rounded: "{rounded.feature}"
    padding: "{spacing.gutter}"
  book-card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    typography: "{typography.card-title}"
    rounded: "{rounded.card}"
    padding: "{spacing.gap}"
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    padding: "{spacing.md}"
    height: "{spacing.touch}"
  button-primary-pressed:
    backgroundColor: "{colors.primary-pressed}"
    textColor: "{colors.on-primary}"
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "{spacing.touch}"
  search-field:
    backgroundColor: "{colors.inset}"
    textColor: "{colors.muted}"
    typography: "{typography.body}"
    rounded: "{rounded.control}"
    height: "{spacing.touch}"
  chip-selected:
    backgroundColor: "{colors.sage}"
    textColor: "{colors.primary}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    height: "{spacing.touch}"
  navigation:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.muted}"
    typography: "{typography.caption}"
    height: "{spacing.navigation}"
  status-due:
    backgroundColor: "{colors.warning-surface}"
    textColor: "{colors.warning}"
    typography: "{typography.caption}"
    rounded: "{rounded.pill}"
  status-error:
    backgroundColor: "{colors.error-surface}"
    textColor: "{colors.error}"
    typography: "{typography.caption}"
    rounded: "{rounded.pill}"
  reader-page:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    padding: "{spacing.md}"
  divider:
    backgroundColor: "{colors.line}"
    height: 1px
  control-outline:
    backgroundColor: "{colors.control-line}"
    height: 1px
---

## Overview

E-Library brings the reference’s warm paper surfaces, forest-green actions, rounded cards, and compact discovery layout to a mobile library. Book covers lead discovery. Loan dates and reading progress take priority after borrowing.

The primary flow is Home or Browse → Book details → Choose format → Borrow → Read or listen. My Library holds loans and saved books. Guests can discover books and view details. Sign in when borrowing, saving, or opening personal content, then return to the original context.

[Mobile wireframes](designs/index.html) · [E-Library OpenAPI](http://localhost:8000/api/openapi.json) · [DESIGN.md specification](https://github.com/google-labs-code/design.md/blob/main/docs/spec.md)

## Colors

Use `canvas` for screen backgrounds, `surface` for grouped content, and `inset` for fields and cover mats. Use `primary` for the main action, focused controls, and active navigation. Use `sage` to mark selections and frame featured content. Set body text in `ink` and supporting text in `muted`. Pair availability and due states with explicit text. Use `line` for decorative dividers and `control-line` when a field or control needs a visible boundary.

Keep text and controls on opaque surfaces. If a banner includes photography, place it alongside text on the feature panel. Meet WCAG AA contrast and keep a visible focus indicator.

## Typography

Use Inter throughout the interface. Set screen headings in bold with slightly tighter spacing. Use regular body text and medium-weight metadata, with bolder controls and section titles. Fall back to the system sans-serif when needed. Use tabular figures for page numbers, times, and loan counts. Let text scale with system settings and wrap loan terms and action labels. The PDF retains its embedded typography.

## Layout

Design for a 390 logical-pixel reference width with 20-pixel side gutters and 12-pixel grid gaps. DESIGN.md dimensions map to Flutter logical pixels. Use a two-column cover grid when the content fits. Switch to a one-column list on narrow screens or when larger text would truncate essential content.

Use platform safe areas around top bars and bottom controls. Keep Home, Browse, My Library, and Profile in the bottom navigation. Push detail, sign-in, and media screens above the tabs. Keep the primary detail action above the bottom inset and reserve scroll space for it. Use 48 × 48 logical pixels as the minimum interactive target.

## Elevation & Depth

Build hierarchy with the canvas, surface fills, and light hairlines. Cover mats fill empty space around variable artwork. Give bottom sheets a scrim and a clear edge. Reserve shadows for floating surfaces.

## Shapes

Use 8-pixel corners on 2:3 covers, 14 on fields and buttons, 20 on cards, and 24 on the feature panel. Use pills for category filters and short status labels. Keep selected chips distinct with a fill and an accessible selected state.

## Motion & Micro-interaction

Keep feature banners static until the user advances. Use Material Fade Through for screen changes in the account flow. The current content fades out before the next screen fades and scales in. Keep the top bar still. Use quick press feedback and a short sheet transition. Honor reduced motion with immediate state changes and a text label during requests. During borrow, renew, and return, keep the initiating action visible with a pending label and prevent repeat taps. Update loan state from the server response.

## Voice & Content Strategy

Lead with the action or outcome. Use “Borrow book,” “Read PDF,” “Play audiobook,” and “Due 28 Dec.” On errors, give the next available action, such as “Loan limit reached. View active loans.” Show field-level sign-in errors next to the field and keep entered email visible. Use “No books match these filters” with “Clear filters,” and “No active loans” with “Browse books.” For a temporarily unavailable feed, use “Couldn’t load books” with “Try again.”

## Components

The wireframe catalog covers the member-facing screens, overlays, widgets, and representative states below. Push registration, token refresh, and stats synchronization happen in the background. Administrative uploads and service diagnostics sit outside the reader-facing app.

| Screen or component | Behavior and API |
| --- | --- |
| **Home** | Search entry opens Browse. Category chips come from `GET /api/categories`. Show an active banner from `/api/banners` when present and actionable, followed by Featured and Trending from `/api/books/featured` and `/api/books/trending`. Show Continue reading for a signed-in member with resumable titles via `/api/users/continue-reading`. Collapse empty sections. If the catalog is empty, show a clear empty state. |
| **Browse** | Browse `GET /api/books` with category, format, status, and sort where offered. Search title, author, or ISBN through `/api/books/search`, using its category and format filters. Suggestions come from `/api/books/search/suggestions`. Preserve the query, filter state, and scroll position when returning from a book. Paginate results and offer a retry at the point of failure. |
| **Book card and details** | Show cover, title, author, and formats. Use a neutral cover fallback and keep book names available to assistive technology. Details use `GET /api/books/{id}`, with summary, similar books, and reviews on demand via their respective subpaths. Show rating with its count when present. Save opens the shelf picker backed by `/api/users/library/{book_id}`. Available digital formats lead to borrowing. Physical listings show availability and shelf location when supplied. |
| **Borrow sheet** | Show server-supported formats, loan period, and capacity from `GET /api/borrows/limits`. Submit the chosen format to `POST /api/borrows`. On success, show the actual due date and offer the permitted next action. On a limit or availability error, keep the selection and show recovery in the sheet. |
| **My Library** | Use Loans and Saved as the main views. Active loans and history come from `GET /api/borrows/active` and `GET /api/borrows`. Show format, due date, and any due or overdue state. Use the borrow record for renew and return, and confirm before ending a loan. Saved shelves come from `GET /api/users/library`; opening a saved book leads to its details. |
| **PDF reader** | Open an eligible loan using the temporary URL from `GET /api/books/{id}/pdf`. Provide back, page position, and jump to page. Restore the last saved page and update `POST /api/users/reading-progress` at reading checkpoints. On an expired link, request a fresh one. If access has ended, return the member to the book or loan record. |
| **Audiobook player** | Load chapters via `GET /api/books/{id}/chapters` and request signed media via `/api/books/{id}/audio/{chapter_id}`. Provide chapter selection, play/pause, seek, elapsed and remaining time. Use the shared progress endpoint for supported progress fields. Treat exact cross-device audio-position restore as pending API confirmation. |
| **Onboarding, profile, and sign-in** | Start signed-out readers on a 3-slide illustrated welcome carousel with a brief description. Offer Create an account and Sign in. Use `/api/auth` routes for sign-in, account creation, email verification, password reset, password changes, and session management. Profile edits use `/api/users/profile`. After verification or password reset, offer the action that returns the member to sign-in. |
| **Notifications** | Show the unread badge on Home using `/api/notifications/unread-count`. Use `/api/notifications` for the inbox, unread filtering, individual read and delete actions, and bulk mark-as-read. Read details from the list item and use its action payload when it can be resolved. Populate notification toggles from `/api/notifications/preferences`. Use the platform permission prompt and register or remove the push token through `/api/users/devices`. |
| **Reading activity** | Show period-scoped stats from `/api/users/stats` and earned and locked achievements from `/api/users/achievements`. Use `/api/users/goals` to list, create, edit, or deactivate reading goals. Show current and target values together. Confirm when the reader stops tracking a goal. |
| **Physical copy lookup** | Offer manual code entry from Browse for signed-in members via `POST /api/books/scan`. Show the returned copy status and location. |
| **Feedback and session recovery** | Use section-level skeletons on first load and preserve existing content while refreshing. A network failure gets an inline retry. Evaluate the API’s `status.code` even on HTTP 200. On an expired bearer session, refresh once, then prompt for sign-in if recovery fails. Preserve the current screen context. For uncertain loan actions, reload the current record before asking the member to retry. |

## Do's and Don'ts

- Give Save and Borrow distinct labels, states, and confirmation paths.
- Show a specific due date when available, even when an overdue or due-soon label is present.
- Keep filter, navigation, and playback controls usable with large text, screen readers, and reduced motion.
- Don’t add prices, a shopping cart, or a waitlist. Keep the sample titles and due dates in the wireframes out of production UI.
- Don’t offer EPUB or offline access based on this contract. The documented digital access routes issue temporary URLs for PDFs and audio chapters.
