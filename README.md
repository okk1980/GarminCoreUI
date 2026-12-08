# GarminCoreUI

Shared Connect IQ AMOLED UI & UA library for Fenix 8+ Garmin watch apps (`454×454`, `416×416`, `390×390`, plus MIP fallbacks). Provides one unified **Midnight Slate** solid stepped-surface visual language across apps (zero wireframe borders on resting tiles, subtle `2px` accent focus rings for 5-button navigation, soft `20px` corners), per-app hero accent, 3-tier `UI_Size` scaling (`0=Normal`, `1=Large`, `2=Extra Large`), cached system vector fonts, round-screen chord & text wrapping, screen/grid touch hit-testing, `Properties -> Storage` baseline sync, and an opt-in 5-tap Developer Mode inside `CoreAboutView`.

---

## 1. UI / UA Governance Rule (Anti-Bloat Policy)

To keep all Garmin apps visually and behaviorally consistent **without** flooding `GarminCoreUI` with slightly different per-app styles:

1. **Check `GarminCoreUI` first:** Before defining any color, font tier, spacing/radius token, touch helper, settings sync helper, or common screen (`About`, header pill, scroll thumb, dismiss hint) in an app, inspect this catalog and reuse what already exists.
2. **Map to existing tiers over inventing near-duplicates:** Prefer reusing an existing canonical font tier, color token, or control pattern rather than adding a 2–3 px variant for a single app.
3. **Validate cross-app value before promoting to Core:** Only promote a new style, typography tier, or component into `GarminCoreUI` if it represents a genuinely common cross-app control or semantic role (e.g. buttons, timestamps, about screen, opt-in dev mode). Keep domain-specific badges and icons (e.g. pill bottles, medication badges) inside the host app's thin `UITheme` facade.
4. **Ask the user when unclear:** If it is ambiguous whether a needed style should reuse an existing core primitive, stay app-local, or introduce a new central core style, **ask the user explicitly before adding anything to `GarminCoreUI`**.

---

## 2. Design Principles & Scope Split

- **32 KB Glance Safe:** Only `CoreTheme` carries `(:glance)`. `CoreText`, `CoreScreen`, `CoreInput` (`DragScrollTracker`), `CoreSettings`, and `CoreAboutView` are unannotated (foreground-only) so they never consume the 32 KB Glance RAM budget.
- **Zero-Coupling Resources:** Never hardcodes `Rez.Strings.*` or bundled `.fnt` files. Uses Fenix 8+'s built-in system vector fonts (`Graphics.getVectorFont`) with bitmap `Graphics.FONT_*` fallbacks; host apps pass localized strings to `CoreAboutView` and `CoreText.drawDismissHint()`.
- **Strict `-l 3` Typecheck:** Compiles with zero errors and zero warnings under `project.typecheck = 3`.

---

## 3. Component Catalog

### 3.1 `CoreTheme` (`source/CoreTheme.mc` — `(:glance)`)

#### Palette & Geometry Tokens (Midnight Slate — Solid Stepped Surfaces)
- **Stepped Slate Surfaces (Borderless Elevation):** `COLOR_BG` (`0x0D111A`), `COLOR_MODAL_BG` (`0x0D111A`), `COLOR_HEADER_BG` (`0x141A26` top header band), `COLOR_CARD_BG` (`0x171D2B` resting tile), `COLOR_CARD_ELEVATED` (`0x21283B` active/hero tile), `COLOR_CARD_BORDER` (`0x252E44` subtle divider), `COLOR_TRACK_BG` (`0x232C40`), `COLOR_TINT_OK` (`0x123828`), `COLOR_TINT_WARN` (`0x25201D`), `COLOR_TINT_ERR` (`0x2A1921`), `COLOR_ICON_BG_WARN` (`0x36291A`), `COLOR_ICON_BG_ERR` (`0x4A1F28`).
- **Semantic Statuses & Accents:** `COLOR_EMERALD` (`0x00E676`), `COLOR_AMBER_GOLD` (`0xF39237`), `COLOR_ALERT_RED` (`0xFF3D00`), `COLOR_CYAN` (`0x00D0FF`), `COLOR_NEON_ORANGE` (`0xF46524`).
- **Text Hierarchy:** `COLOR_TEXT_PRIMARY` (`0xF8FAFC`), `COLOR_TEXT_BODY` (`0xC8D1E3`), `COLOR_TEXT_MUTED` (`0x9BA6BD`), `COLOR_TEXT_DIM` (`0x7C879E`).
- **Radii & Focus:** `RADIUS_CARD` (`20`), `RADIUS_BUTTON` (`12`), `RADIUS_BADGE` (`8`), `RADIUS_PILL` (`14`). Resting tiles and pills have **zero borders**; 5-button hardware focus uses a subtle `2px` accent outline.
- **Per-App Hero Accent:** `setAccent(accent, accentDim)`, `getAccent()`, `getAccentDim()`.

#### `UI_Size` Scaling (`0=Normal`, `1=Large`, `2=Extra Large`)
- Constants: `UI_SIZE_NORMAL = 0`, `UI_SIZE_LARGE = 1`, `UI_SIZE_XLARGE = 2`.
- API: `setUiSize(size)`, `refreshUiSize()` (read-only cache hit from Storage for Glance), `syncUiSizeFromProperties()` (baseline-tracked sync from `Properties["UI_Size"]`), `getUiSize()`, `isNormalUi()`, `isLargeUi()`, `isExtraLargeUi()`.

#### Canonical Vector Typography Tiers
Built-in face chains (`loadVectorFont(faces, size, fallback)`):
- Bold: `BarlowCondensed-SemiBold` → `BarlowCondensedBold` → `RobotoCondensedBold` → `BionicBold` → `RobotoMedium`
- Regular: `BarlowCondensed-Medium` → `RobotoCondensedRegular` → `BionicMedium` → `RobotoRegular`

| Method | Role | Normal (`0`) | Large (`1`) | Extra Large (`2`) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `getFontTitle(screenH)` | Primary view / card hero titles | `39 / 34 / 29` | `44 / 38 / 33` | `49 / 42 / 36` | `>=416 / >=360 / compact` |
| `getFontTime(screenH)` | Timestamps, clocks, compact section titles | `30 / 26 / 22` | `36 / 31 / 26` | `42 / 36 / 30` | Canonical time display |
| `getFontKeypad(screenH)` | Numeric keypad / large metric tiles | `28 / 24` | `32 / 27` | `36 / 30` | `>=416 / <416` |
| `getFontCardTitle(screenH)` | Secondary card headlines & bold action labels | `26 / 23` | `30 / 26` | `34 / 29` | Bold; reuse for bold inline actions |
| `getFontButton(btnH)` | Primary interactive buttons & controls | `24 / 22 / 20 / 18` | `29 / 26 / 23 / 20` | `33 / 29 / 26 / 22` | Scales by `btnH >= 44 / 38 / 32 / <32` |
| `getFontBody()` | Regular body copy, subtitles, units | `26` | `30` | `34` | Regular face |
| `getFontBadge()` | Status badges, header pills, dismiss cues | `22` | `25` | `28` | Bold uppercase |
| `getFontMicro()` | Compact auxiliary tags | `21` | `24` | `27` | Bold |
| `getFontGlanceHeader(h)` | Glance Row 1 title (`>=85 / <85`) | `29 / 24` | `32 / 26` | `35 / 28` | `(:glance)` |
| `getFontGlanceDetail(h)` | Glance Row 2 primary detail (`>=85 / <85`) | `32 / 26` | `35 / 29` | `38 / 31` | `(:glance)` |

#### Glance-Safe Geometry & Drawing Primitives
- `getSafeChordWidth(d, yTop, yBottom, margin)` — maximum unclipped horizontal width inside a circular bezel.
- `truncateText(dc, text, font, maxWidth)` — safe single-line `".."` truncation.
- `drawStatusPill(dc, leftX, topY, label, textColor, bgColor, borderColor, font)` — returns pill width.
- `drawProgressBar(dc, x, y, w, h, pct, fillColor)`.

### 3.2 `CoreText` (`source/CoreText.mc` — foreground-only)
- `breakLongWord(dc, word, font, maxWidth)`
- `wrapText(dc, text, font, maxWidth)`
- `wrapTextAtY(dc, text, font, fallbackWidth, screenD, startY, lineH, useChord, margin)` — per-line circular chord-aware word wrapping.
- `drawHeaderPill(dc, screenW, topY, label, fallbackLabel, fillColor, borderColor, textColor)` — returns pill height.
- `drawDismissHint(dc, w, h, y, maxW, hintFull, hintShort)` — chord-safe dismissal footer (`< SWIPE RIGHT OR BACK` / `< SWIPE / BACK`), returns next Y.
- `drawScrollIndicator(dc, w, h, scrollOffset, maxScroll, visibleH, totalContentH)` — right-bezel scroll thumb.
- `drawFocusRing(dc, x, y, w, h, radius, color)` — subtle `2px` accent focus outline for 5-button navigation.

### 3.3 `CoreScreen` (`source/CoreScreen.mc` — foreground-only)
- `getScreenTier(screenD)` → `TIER_COMPACT` (`<400`), `TIER_STANDARD` (`400..449`), `TIER_LARGE` (`>=450`).
- `getSafeCardWidth(screenW)` → `0.78 * screenW` (safe unmasked card width on round AMOLED displays).
- `getHeaderTopY(screenH)` → `max(22, 0.068 * screenH)`.
- `getQuadrantBounds(idx, w, h, leftRatio, topRatio, gridHRatio, gap)` & `getGridCellBounds(...)`.

### 3.4 `CoreInput` & `DragScrollTracker` (`source/CoreInput.mc` — foreground-only)
- `class DragScrollTracker`: 1:1 touch drag delta tracker (`processDrag(dragEvent)`, `lastDelta`).
- `CoreInput.hitTestQuadrant2x2(x, y, w, h, minYRatio, maxYRatio, midYRatio)` → `0..3` or `-1`.
- `CoreInput.hitTestGrid(x, y, cols, rows, left, top, totalW, totalH)` → `0..(cols*rows-1)` or `-1`.
- `CoreInput.hitTestYBand(y, h, minRatio, maxRatio)` and `CoreInput.hitTestRect(x, y, rx, ry, rw, rh)`.

### 3.5 `CoreSettings` (`source/CoreSettings.mc` — foreground-only)
- **Connect IQ Mobile Baseline Sync:** `syncNumberProp(propKey, storageKey, baseKey, defaultVal, minVal, maxVal)` and `syncBoolProp(propKey, storageKey, baseKey, defaultVal)`.
- **Opt-In Developer Mode Storage (`"core_dev_mode"`):**
  - `isDevModeEnabled() as Boolean`
  - `setDevModeEnabled(enabled as Boolean) as Void`
  - `toggleDevMode() as Boolean`

### 3.6 `CoreAboutView` & `CoreAboutDelegate` (`source/CoreAboutView.mc` — foreground-only)
Scrollable About screen (Header Pill → App Name Card → Version Card → Privacy/Storage Card → Dismiss Hint) with **opt-in 5-tap Developer Mode**:
- **Disabled by default:** Individual apps decide whether Developer Mode makes sense. If `:enableDevMode` is omitted or `false` (and no custom `:devModeGetter`/`:onDevToggle` pair is passed), the Version card is plain read-only with no Dev Mode badge or tap counter.
- **Built-in Opt-In (recommended):** Pass `:enableDevMode => true` (and optionally `:onDevToggle => method(:onDevModeToggled)` for app-specific feedback like haptics). Tapping the Version card 5 times within 4 seconds per tap (or pressing `START`/`ENTER` 5 times) shows a 5-dot progress indicator, persists the toggled state via `CoreSettings.setDevModeEnabled(...)`, and invokes `:onDevToggle(newState)` if provided.
- **Custom Storage Override:** Optionally pass both `:devModeGetter` (`Method() as Boolean`) and `:onDevToggle` (`Method(enabled as Boolean) as Void`) if an app manages its own storage key.

```monkeyc
var aboutView = new CoreAboutView({
    :header        => WatchUi.loadResource(Rez.Strings.AboutHeader) as String,
    :appName       => WatchUi.loadResource(Rez.Strings.AboutAppFullName) as String,
    :versionTitle  => WatchUi.loadResource(Rez.Strings.AboutVersionTitle) as String,
    :versionValue  => WatchUi.loadResource(Rez.Strings.AboutVersionValue) as String,
    :versionHint   => WatchUi.loadResource(Rez.Strings.AboutVersionTapHint) as String,
    :infoTitle     => WatchUi.loadResource(Rez.Strings.AboutStorageTitle) as String,
    :infoBody      => WatchUi.loadResource(Rez.Strings.AboutStorageBody) as String,
    :devOnBadge    => WatchUi.loadResource(Rez.Strings.DevModeOnBadge) as String,
    :devOffBadge   => WatchUi.loadResource(Rez.Strings.DevModeOffBadge) as String,
    :dismissFull   => WatchUi.loadResource(Rez.Strings.DismissHintFull) as String,
    :dismissShort  => WatchUi.loadResource(Rez.Strings.DismissHintShort) as String,
    :enableDevMode => true,                        // Opt-in 5-tap Dev Mode via CoreSettings
    :onDevToggle   => method(:onDevModeToggled)    // Optional callback (e.g. play haptics)
});
WatchUi.pushView(aboutView, new CoreAboutDelegate(aboutView), WatchUi.SLIDE_LEFT);
```

---

## 4. Wiring into a Connect IQ Project

1. Add as a Git submodule at `libs/garmin-core-ui`:
   ```bash
   git submodule add https://github.com/okk1980/GarminCoreUI.git libs/garmin-core-ui
   ```
2. Include in `monkey.jungle`:
   ```ini
   project.typecheck = 3
   base.sourcePath = source;libs/garmin-core-ui/source;source-test;libs/garmin-core-ui/source-test
   ```
3. Define `UI_Size` (`0=Normal`, `1=Large`, `2=Extra Large`) in the host app's `properties.xml` and `settings.xml`, then sync on app start and `onSettingsChanged()`:
   ```monkeyc
   CoreTheme.setAccent(CoreTheme.COLOR_NEON_ORANGE, CoreTheme.COLOR_TINT_WARN);
   CoreTheme.syncUiSizeFromProperties();
   ```
4. Unit tests in `libs/garmin-core-ui/source-test/CoreUiTests.mc` automatically compile and run with the host app's `monkeyc -t` test suite.
