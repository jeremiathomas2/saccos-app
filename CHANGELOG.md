# T20 Kiganjani — Wallet-Style Restyle Changelog

Visual and interaction upgrade only. No screens removed, no flows changed, no
new business logic. Brand blue `#001CED` remains the only accent.

## Design tokens — `lib/app/theme.dart`

- Rewrote `AppColors` to spec: canvas `#F0F1F4`, card `#FFFFFF`, tile `#E9EBEF`,
  soft tint `#EEF1FF`, text `#101828` / `#667085` / `#98A2B3`, border `#E8ECF2`,
  semantic success/warning/error/info + AA-safe `*Text` variants.
- Added wallet palette (`walletFrontA/B`, `walletBodyA/B`, `brandBack #6F7FFF`),
  3-stop brand gradient, `walletBody`/`walletFront` gradients.
- Added `AppRadii` (hero 32, card 20–22, input 14, chip 16, pill 30),
  `AppSpacing`, `AppMotion` (fast 120ms / normal 240ms, ease-out, press 0.98).
- `GoogleFonts.inter` as the typeface (Google Sans unavailable; Inter is the
  documented fallback). Tabular numerals for money.
- Scaffold background = canvas color; card shadow `0 4 14 rgba(16,24,40,.05)`;
  TabBar theme moved into the theme.
- Backward-compat aliases kept (`danger`, `brandSurface`, `surface`) so
  untouched call sites keep working.
- New `context.cardDecoration()` helper.

## New shared component library — `lib/core/widgets/`

- `header.dart` — `Pressable` (0.98 press scale), `RoundIconButton` (46px
  circle, badge support), `RoundHeaderBar` (round button / centered title +
  subtitle / round button).
- `wallet_hero.dart` — `WalletHeroCard` (262px): `#6F7FFF` back strip +
  `#B4BEFF→#5565FF` front membership card peeking above the `#1F36F6→#0A1AA6`
  wallet body (radius 32, dashed inner stitch, blue shadow), large balance with
  TZS suffix, glass "Add savings" pill, round glass transfer/hide buttons, and
  `WalletStat` sub-tiles. Plus `StaffHeroCard` (KPI-tile variant for staff
  dashboards).
- `quick_transfer.dart` — `QuickTransferRow`/`QuickTransferContact`: dashed
  circular Add button, thin divider, 60px pastel avatar circles with initials.
- `sheets.dart` — `AppSheet`/`showAppSheet` (top radius 32, drag handle, dimmed),
  `SlideToConfirm` (pill track + circular primary thumb) for money actions,
  `TxnCard`/`TxnCardStrip` horizontal transaction cards, `StatusBadge`,
  document-upload tiles (dashed primary when empty, green check when done),
  timelines.
- `glass_nav_bar.dart` — replaced `GlassNavBar` with `FloatingBottomBar`: full
  white bar, top radius 28, soft upward shadow, ≤4 items (icon + 11px label,
  active dark / inactive `#98A2B3`), raised 84px gradient center button with
  `rgba(0,28,237,.35)` shadow. `FloatingNavItem.pageIndex` maps items to pages;
  `kGlassNavBarClearance` retained for scroll padding.
- `buttons.dart` — `GradientButton` now a 54px pill (radius 30) with `Pressable`
  feedback; `GhostButton` white + 1px `#E8ECF2` border.
- `common.dart` — `ActionTile` uses `Pressable`; `StatusChip` uses AA-safe
  bg/fg pairs.
- `lists.dart` — `TransactionRow` uses AA-safe semantic colors.

## Global hidden-balance rule

- `balanceVisibilityProvider` in `lib/core/api/providers.dart`. The wallet
  hero eye button toggles it; `WalletHeroCard`, `TxnCard`, and
  `TransactionRow` mask amounts (`••••`) while it is on.

## Per-screen changes

### Auth flow
- `splash_screen.dart` — kept; inherits new brand tokens.
- `welcome_screen.dart` — full primary-blue brand panel with floating white
  stat chips; pill CTAs; safe-area aware.
- `login_screen.dart` — white canvas, member/staff segmented tabs, 54px pill
  sign-in button, AA-safe error text.
- `activate_screen.dart`, `forgot_password_screen.dart` — token updates
  (canvas background, pill buttons, AA-safe errors).
- Note: OTP, 5-step registration, loan calculator, cashier deposit, and
  Refer-a-Friend screens do not exist in this codebase and were not invented.
  `StepHeader`, OTP-style fields, and upload tiles exist in the component
  library for when those flows are added.

### Shell & member
- `app_shell.dart` — rewritten around `FloatingBottomBar`. Member nav:
  Home / Accounts / Loans / Profile + raised center "More" sheet (Activity,
  Statements, Notifications, Support, Appearance). Staff: Home / Loans /
  [Requests] / Profile + More overflow. Dark-mode toggle lives in More.
- `dashboard_screen.dart` — `RoundHeaderBar` (avatar button, name + greeting +
  member-no subtitle, notification bell with badge), `WalletHeroCard` (savings
  total, shares + loan-balance sub-tiles, hidden-balance toggle),
  `QuickTransferRow` shortcuts, `NextInstallment` card, `TxnCardStrip` recent
  transactions, restyled deposit bottom sheet.
- `accounts_screen.dart` — token pass (canvas, card decoration, AA colors);
  TabBar theme now provided globally.
- `loans_screen.dart`, `loan_detail_screen.dart` — token pass; repayment
  schedule tiles and status chips on new tokens.
- `transactions_screen.dart`, `statements_screen.dart` — token pass;
  `TransactionRow`/`StatusChip` updated components.
- `profile_screen.dart` — token pass; menu tiles on card decoration.
- `notifications_screen.dart`, `support_screen.dart` — token pass;
  support keeps its gradient header, now on spec tokens.

### Staff
- `staff_dashboard_screen.dart` — `StaffHeroCard` KPI treatment, queue cards
  and tiles on card decoration.
- `staff_loan_queue_tab.dart`, `requests_screen.dart` — token pass;
  queue cards, status chips, AA-safe text.
- `loan_detail_screen.dart` (staff) — `_section`/`_scheduleTile` signature
  fixes + token pass.
- `profile_screen.dart` (staff) — token pass.

## Backend connectivity

- `lib/core/api/api_client.dart` — `kApiBaseUrl` defaults to
  `http://192.168.118.126:8000` (override via `--dart-define=API_BASE_URL`).
- Laravel backend (`../saccos`) re-served bound to `0.0.0.0:8000` so LAN
  devices reach it; `GET /api/v1/config` returns 200 on both `127.0.0.1` and
  `192.168.118.126`. Android `usesCleartextTraffic="true"` already set for
  dev HTTP.

## Verification

- `flutter analyze` — no issues.
- `flutter build apk --debug` — compiles clean.
