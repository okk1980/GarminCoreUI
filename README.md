# GarminCoreUI

Shared Connect IQ AMOLED UI library for Fenix 8+ Garmin watch apps (OLED neutrals, `UI_Size` Normal/Large/Extra Large typography scaling, round-screen chord & wrapping helpers, screen/grid touch hit-testing, Settings baseline sync, and reusable `CoreAboutView`).

## Design Principles
- **32 KB Glance Safe:** Only `CoreTheme` carries `(:glance)`. `CoreText`, `CoreScreen`, `CoreInput`, `CoreSettings`, and `CoreAboutView` are foreground-only so Glance memory stays minimal.
- **Zero-Coupling Resources:** Never hardcodes `Rez.Strings.*`; host apps pass localized titles/descriptions to `CoreAboutView` and `CoreText.drawDismissHint()`.
- **Strict `-l 3` Typecheck:** Compiles with zero warnings under `project.typecheck = 3`.

## Wiring into a Connect IQ Project

Add as a Git submodule at `libs/garmin-core-ui`:
```bash
git submodule add https://github.com/okk1980/GarminCoreUI.git libs/garmin-core-ui
```

Include in `monkey.jungle`:
```ini
project.typecheck = 3
base.sourcePath = source;libs/garmin-core-ui/source;source-test;libs/garmin-core-ui/source-test
```

Define `UI_Size` (`0=Normal`, `1=Large`, `2=Extra Large`) in the host app's `properties.xml` and `settings.xml`, then sync on app start and `onSettingsChanged()`:
```monkeyc
CoreTheme.setAccent(CoreTheme.COLOR_CYAN, 0x093A47);
CoreTheme.syncUiSizeFromProperties();
```

