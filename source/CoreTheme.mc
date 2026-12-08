import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Shared Midnight Slate AMOLED theme palette, UI_Size font scaling (Normal / Large / Extra Large),
//! cached vector typography, and Glance-safe chord/pill/progress drawing primitives.
(:glance)
module CoreTheme {

    // Midnight Slate Stepped Surfaces (Borderless Elevation)
    public const COLOR_BG            = 0x0D111A; // Deep midnight navy-graphite canvas
    public const COLOR_MODAL_BG      = 0x0D111A;
    public const COLOR_HEADER_BG     = 0x141A26; // Subtle solid top header band
    public const COLOR_CARD_BG       = 0x171D2B; // Resting borderless solid tile
    public const COLOR_CARD_ELEVATED = 0x21283B; // Elevated / active / hero solid tile
    public const COLOR_CARD_BORDER   = 0x252E44; // Subtle divider / optional stroke
    public const COLOR_TRACK_BG      = 0x232C40; // Progress bar track / neutral button
    public const COLOR_TINT_OK       = 0x123828; // Solid tinted emerald tile (Take / OK / Dev ON)
    public const COLOR_TINT_WARN     = 0x25201D; // Solid warm charcoal-amber tile (Snooze / Warn)
    public const COLOR_TINT_ERR      = 0x2A1921; // Solid deep crimson-slate tile (Skip / Alert)
    public const COLOR_ICON_BG_WARN  = 0x36291A; // Rounded icon badge fill for amber actions
    public const COLOR_ICON_BG_ERR   = 0x4A1F28; // Rounded icon badge fill for alert/skip actions

    // Universal Semantic Statuses & Accents
    public const COLOR_EMERALD       = 0x00E676;
    public const COLOR_AMBER_GOLD    = 0xF39237;
    public const COLOR_ALERT_RED     = 0xFF3D00;
    public const COLOR_CYAN          = 0x00D0FF;
    public const COLOR_NEON_ORANGE   = 0xF46524;

    // Typography Hierarchy
    public const COLOR_TEXT_PRIMARY  = 0xF8FAFC;
    public const COLOR_TEXT_BODY     = 0xC8D1E3;
    public const COLOR_TEXT_MUTED    = 0x9BA6BD;
    public const COLOR_TEXT_DIM      = 0x7C879E;

    // Geometry Radii (Modern Soft-Rounded Solid Surfaces)
    public const RADIUS_CARD         = 20;
    public const RADIUS_BUTTON       = 12;
    public const RADIUS_BADGE        = 8;
    public const RADIUS_PILL         = 14;

    // Unified Text / UI Scaling Tiers
    public const UI_SIZE_NORMAL     = 0;
    public const UI_SIZE_LARGE      = 1;
    public const UI_SIZE_XLARGE     = 2;

    const STORAGE_KEY_UI_SIZE       = "core_ui_size";
    const STORAGE_KEY_PROP_BASE     = "core_prop_base_ui_size";

    // Configurable Hero Accent + Cached Fonts (no private keyword in Monkey C modules)
    var _accentColor as Number = COLOR_NEON_ORANGE;
    var _accentDim as Number = COLOR_TINT_WARN;
    var _uiSize as Number = -1;

    var _facesBold as Array<String> = [
        "BarlowCondensed-SemiBold",
        "BarlowCondensedBold",
        "RobotoCondensedBold",
        "BionicBold",
        "RobotoMedium"
    ] as Array<String>;

    var _facesRegular as Array<String> = [
        "BarlowCondensed-Medium",
        "RobotoCondensedRegular",
        "BionicMedium",
        "RobotoRegular"
    ] as Array<String>;

    var _cachedTitle as Graphics.FontType? = null;
    var _cachedTitleH as Number = 0;
    var _cachedCardTitle as Graphics.FontType? = null;
    var _cachedCardTitleH as Number = 0;
    var _cachedTime as Graphics.FontType? = null;
    var _cachedTimeH as Number = 0;
    var _cachedButton as Graphics.FontType? = null;
    var _cachedButtonSize as Number = 0;
    var _cachedKeypad as Graphics.FontType? = null;
    var _cachedKeypadH as Number = 0;
    var _cachedBody as Graphics.FontType? = null;
    var _cachedBadge as Graphics.FontType? = null;
    var _cachedMicro as Graphics.FontType? = null;
    var _cachedGlanceHeader as Graphics.FontType? = null;
    var _cachedGlanceHeaderSize as Number = 0;
    var _cachedGlanceDetail as Graphics.FontType? = null;
    var _cachedGlanceDetailSize as Number = 0;

    function setAccent(accent as Number, accentDim as Number) as Void {
        _accentColor = accent;
        _accentDim = accentDim;
    }

    function getAccent() as Number {
        return _accentColor;
    }

    function getAccentDim() as Number {
        return _accentDim;
    }

    function _clearFontCache() as Void {
        _cachedTitle = null;
        _cachedTitleH = 0;
        _cachedCardTitle = null;
        _cachedCardTitleH = 0;
        _cachedTime = null;
        _cachedTimeH = 0;
        _cachedButton = null;
        _cachedButtonSize = 0;
        _cachedKeypad = null;
        _cachedKeypadH = 0;
        _cachedBody = null;
        _cachedBadge = null;
        _cachedMicro = null;
        _cachedGlanceHeader = null;
        _cachedGlanceHeaderSize = 0;
        _cachedGlanceDetail = null;
        _cachedGlanceDetailSize = 0;
    }

    function clampUiSize(size as Number) as Number {
        if (size == UI_SIZE_LARGE) {
            return UI_SIZE_LARGE;
        }
        if (size == UI_SIZE_XLARGE) {
            return UI_SIZE_XLARGE;
        }
        return UI_SIZE_NORMAL;
    }

    function setUiSize(size as Number) as Void {
        var norm = clampUiSize(size);
        if (_uiSize != norm) {
            _uiSize = norm;
            _clearFontCache();
        }
        Application.Storage.setValue(STORAGE_KEY_UI_SIZE, norm);
    }

    function refreshUiSize() as Void {
        var raw = Application.Storage.getValue(STORAGE_KEY_UI_SIZE);
        if (raw instanceof Number) {
            var norm = clampUiSize(raw as Number);
            if (_uiSize != norm) {
                _uiSize = norm;
                _clearFontCache();
            }
            return;
        }
        syncUiSizeFromProperties();
    }

    //! Syncs Properties.getValue("UI_Size") into Storage using baseline tracking so neither
    //! on-watch toggles nor Connect IQ Mobile edits overwrite each other unintentionally.
    function syncUiSizeFromProperties() as Void {
        var resolved = UI_SIZE_NORMAL;
        var hasProp = false;
        try {
            var raw = Application.Properties.getValue("UI_Size");
            if (raw != null && raw instanceof Number) {
                resolved = clampUiSize(raw as Number);
                hasProp = true;
            }
        } catch (ex) {
            hasProp = false;
        }

        if (!hasProp) {
            var existing = Application.Storage.getValue(STORAGE_KEY_UI_SIZE);
            var fallback = (existing instanceof Number) ? clampUiSize(existing as Number) : UI_SIZE_NORMAL;
            if (_uiSize != fallback) {
                _uiSize = fallback;
                _clearFontCache();
            }
            return;
        }

        var savedBase = Application.Storage.getValue(STORAGE_KEY_PROP_BASE);
        if (!(savedBase instanceof Number)) {
            Application.Storage.setValue(STORAGE_KEY_PROP_BASE, resolved);
            if (Application.Storage.getValue(STORAGE_KEY_UI_SIZE) == null) {
                setUiSize(resolved);
            } else {
                refreshUiSize();
            }
            return;
        }

        if ((savedBase as Number) != resolved) {
            Application.Storage.setValue(STORAGE_KEY_PROP_BASE, resolved);
            setUiSize(resolved);
        } else {
            refreshUiSize();
        }
    }

    function getUiSize() as Number {
        if (_uiSize < 0) {
            refreshUiSize();
        }
        return (_uiSize >= 0) ? _uiSize : UI_SIZE_NORMAL;
    }

    function isNormalUi() as Boolean {
        return getUiSize() == UI_SIZE_NORMAL;
    }

    function isLargeUi() as Boolean {
        return getUiSize() == UI_SIZE_LARGE;
    }

    function isExtraLargeUi() as Boolean {
        return getUiSize() == UI_SIZE_XLARGE;
    }

    function loadVectorFont(
        faces as Array<String>,
        size as Number,
        fallback as Graphics.FontDefinition
    ) as Graphics.FontType {
        if (Graphics has :getVectorFont) {
            try {
                var vFont = Graphics.getVectorFont({ :face => faces, :size => size });
                if (vFont != null) {
                    return vFont;
                }
            } catch (ex) {
            }
        }
        return fallback;
    }

    function getFontTitle(screenH as Number) as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedTitleH == screenH && _cachedTitle != null) {
            return _cachedTitle as Graphics.FontType;
        }
        _cachedTitleH = screenH;
        var size = 39;
        var fallback = Graphics.FONT_LARGE;
        if (ui == UI_SIZE_XLARGE) {
            size = (screenH >= 416) ? 49 : ((screenH >= 360) ? 42 : 36);
            fallback = Graphics.FONT_LARGE;
        } else if (ui == UI_SIZE_LARGE) {
            size = (screenH >= 416) ? 44 : ((screenH >= 360) ? 38 : 33);
            fallback = Graphics.FONT_LARGE;
        } else {
            size = (screenH >= 416) ? 39 : ((screenH >= 360) ? 34 : 29);
            fallback = (screenH >= 400) ? Graphics.FONT_LARGE : Graphics.FONT_MEDIUM;
        }
        _cachedTitle = loadVectorFont(_facesBold, size, fallback);
        return _cachedTitle as Graphics.FontType;
    }

    function getFontCardTitle(screenH as Number) as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedCardTitleH == screenH && _cachedCardTitle != null) {
            return _cachedCardTitle as Graphics.FontType;
        }
        _cachedCardTitleH = screenH;
        var size = 26;
        var fallback = Graphics.FONT_SMALL;
        if (ui == UI_SIZE_XLARGE) {
            size = (screenH >= 416) ? 34 : 29;
            fallback = Graphics.FONT_MEDIUM;
        } else if (ui == UI_SIZE_LARGE) {
            size = (screenH >= 416) ? 30 : 26;
            fallback = Graphics.FONT_MEDIUM;
        } else {
            size = (screenH >= 416) ? 26 : 23;
        }
        _cachedCardTitle = loadVectorFont(_facesBold, size, fallback);
        return _cachedCardTitle as Graphics.FontType;
    }

    //! Canonical typography for timestamps, scheduled times, and compact section headers.
    function getFontTime(screenH as Number) as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedTimeH == screenH && _cachedTime != null) {
            return _cachedTime as Graphics.FontType;
        }
        _cachedTimeH = screenH;
        var size = 30;
        var fallback = Graphics.FONT_XTINY;
        if (ui == UI_SIZE_XLARGE) {
            size = (screenH >= 416) ? 42 : ((screenH >= 360) ? 36 : 30);
            fallback = Graphics.FONT_SMALL;
        } else if (ui == UI_SIZE_LARGE) {
            size = (screenH >= 416) ? 36 : ((screenH >= 360) ? 31 : 26);
            fallback = Graphics.FONT_TINY;
        } else {
            size = (screenH >= 416) ? 30 : ((screenH >= 360) ? 26 : 22);
            fallback = Graphics.FONT_XTINY;
        }
        _cachedTime = loadVectorFont(_facesBold, size, fallback);
        return _cachedTime as Graphics.FontType;
    }

    //! Height-adaptive typography for primary action buttons and interactive controls.
    function getFontButton(btnH as Number) as Graphics.FontType {
        var ui = getUiSize();
        var size = 24;
        var fallback = Graphics.FONT_SMALL;
        if (ui == UI_SIZE_XLARGE) {
            size = (btnH >= 44) ? 33 : ((btnH >= 38) ? 29 : ((btnH >= 32) ? 26 : 22));
            fallback = (btnH >= 36) ? Graphics.FONT_MEDIUM : Graphics.FONT_TINY;
        } else if (ui == UI_SIZE_LARGE) {
            size = (btnH >= 44) ? 29 : ((btnH >= 38) ? 26 : ((btnH >= 32) ? 23 : 20));
            fallback = (btnH >= 36) ? Graphics.FONT_SMALL : Graphics.FONT_TINY;
        } else {
            size = (btnH >= 44) ? 24 : ((btnH >= 38) ? 22 : ((btnH >= 32) ? 20 : 18));
            fallback = (btnH >= 36) ? Graphics.FONT_SMALL : Graphics.FONT_XTINY;
        }
        if (_cachedButtonSize == size && _cachedButton != null) {
            return _cachedButton as Graphics.FontType;
        }
        _cachedButtonSize = size;
        _cachedButton = loadVectorFont(_facesBold, size, fallback);
        return _cachedButton as Graphics.FontType;
    }

    function getFontKeypad(screenH as Number) as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedKeypadH == screenH && _cachedKeypad != null) {
            return _cachedKeypad as Graphics.FontType;
        }
        _cachedKeypadH = screenH;
        var size = 28;
        var fallback = Graphics.FONT_MEDIUM;
        if (ui == UI_SIZE_XLARGE) {
            size = (screenH >= 416) ? 36 : 30;
            fallback = Graphics.FONT_LARGE;
        } else if (ui == UI_SIZE_LARGE) {
            size = (screenH >= 416) ? 32 : 27;
            fallback = Graphics.FONT_LARGE;
        } else {
            size = (screenH >= 416) ? 28 : 24;
        }
        _cachedKeypad = loadVectorFont(_facesBold, size, fallback);
        return _cachedKeypad as Graphics.FontType;
    }

    function getFontBody() as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedBody != null) {
            return _cachedBody as Graphics.FontType;
        }
        var size = 26;
        var fallback = Graphics.FONT_SMALL;
        if (ui == UI_SIZE_XLARGE) {
            size = 34;
            fallback = Graphics.FONT_LARGE;
        } else if (ui == UI_SIZE_LARGE) {
            size = 30;
            fallback = Graphics.FONT_MEDIUM;
        }
        _cachedBody = loadVectorFont(_facesRegular, size, fallback);
        return _cachedBody as Graphics.FontType;
    }

    function getFontBadge() as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedBadge != null) {
            return _cachedBadge as Graphics.FontType;
        }
        var size = 22;
        var fallback = Graphics.FONT_TINY;
        if (ui == UI_SIZE_XLARGE) {
            size = 28;
            fallback = Graphics.FONT_MEDIUM;
        } else if (ui == UI_SIZE_LARGE) {
            size = 25;
            fallback = Graphics.FONT_SMALL;
        }
        _cachedBadge = loadVectorFont(_facesBold, size, fallback);
        return _cachedBadge as Graphics.FontType;
    }

    function getFontMicro() as Graphics.FontType {
        var ui = getUiSize();
        if (_cachedMicro != null) {
            return _cachedMicro as Graphics.FontType;
        }
        var size = 21;
        var fallback = Graphics.FONT_TINY;
        if (ui == UI_SIZE_XLARGE) {
            size = 27;
            fallback = Graphics.FONT_SMALL;
        } else if (ui == UI_SIZE_LARGE) {
            size = 24;
            fallback = Graphics.FONT_SMALL;
        }
        _cachedMicro = loadVectorFont(_facesBold, size, fallback);
        return _cachedMicro as Graphics.FontType;
    }

    function getFontGlanceHeader(glanceH as Number) as Graphics.FontType {
        var ui = getUiSize();
        var size = (glanceH >= 85) ? 29 : 24;
        var fallback = Graphics.FONT_SMALL;
        if (ui == UI_SIZE_XLARGE) {
            size = (glanceH >= 85) ? 35 : 28;
            fallback = Graphics.FONT_MEDIUM;
        } else if (ui == UI_SIZE_LARGE) {
            size = (glanceH >= 85) ? 32 : 26;
            fallback = Graphics.FONT_MEDIUM;
        }
        if (_cachedGlanceHeaderSize == size && _cachedGlanceHeader != null) {
            return _cachedGlanceHeader as Graphics.FontType;
        }
        _cachedGlanceHeaderSize = size;
        _cachedGlanceHeader = loadVectorFont(_facesBold, size, fallback);
        return _cachedGlanceHeader as Graphics.FontType;
    }

    function getFontGlanceDetail(glanceH as Number) as Graphics.FontType {
        var ui = getUiSize();
        var size = (glanceH >= 85) ? 32 : 26;
        var fallback = Graphics.FONT_MEDIUM;
        if (ui == UI_SIZE_XLARGE) {
            size = (glanceH >= 85) ? 38 : 31;
            fallback = Graphics.FONT_LARGE;
        } else if (ui == UI_SIZE_LARGE) {
            size = (glanceH >= 85) ? 35 : 29;
            fallback = Graphics.FONT_LARGE;
        }
        if (_cachedGlanceDetailSize == size && _cachedGlanceDetail != null) {
            return _cachedGlanceDetail as Graphics.FontType;
        }
        _cachedGlanceDetailSize = size;
        _cachedGlanceDetail = loadVectorFont(_facesBold, size, fallback);
        return _cachedGlanceDetail as Graphics.FontType;
    }

    //! Maximum unclipped horizontal chord width inside circular screen of diameter d
    //! across vertical span [yTop, yBottom] with bezel safety margin.
    function getSafeChordWidth(d as Number, yTop as Number, yBottom as Number, margin as Number) as Number {
        var r = d.toFloat() / 2.0f;
        var rSafe = r - margin.toFloat();
        if (rSafe <= 0.0f) {
            return 0;
        }
        var dTop = yTop.toFloat() - r;
        if (dTop < 0.0f) { dTop = -dTop; }
        var dBot = yBottom.toFloat() - r;
        if (dBot < 0.0f) { dBot = -dBot; }
        var dy = (dTop > dBot) ? dTop : dBot;
        if (dy >= rSafe) {
            return 0;
        }
        return (2.0f * Math.sqrt((rSafe * rSafe) - (dy * dy))).toNumber();
    }

    //! Truncates single-line text safely with ".." if it exceeds maxWidth.
    function truncateText(
        dc as Graphics.Dc,
        text as String,
        font as Graphics.FontType,
        maxWidth as Number
    ) as String {
        if (text.length() == 0 || maxWidth <= 0) {
            return "";
        }
        if (dc.getTextWidthInPixels(text, font) <= maxWidth) {
            return text;
        }
        var cut = text;
        while (cut.length() > 3 && dc.getTextWidthInPixels(cut + "..", font) > maxWidth) {
            var next = cut.substring(0, cut.length() - 1);
            if (next == null) {
                break;
            }
            cut = next;
        }
        return cut + "..";
    }

    function drawStatusPill(
        dc as Graphics.Dc,
        leftX as Number,
        topY as Number,
        label as String,
        textColor as Number,
        bgColor as Number,
        borderColor as Number,
        font as Graphics.FontType
    ) as Number {
        var textW = dc.getTextWidthInPixels(label, font);
        var fontH = dc.getFontHeight(font);
        var pillW = textW + 14;
        var pillH = fontH + 6;
        dc.setColor(bgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(leftX, topY, pillW, pillH, RADIUS_BADGE);
        if (borderColor != bgColor && borderColor >= 0) {
            dc.setColor(borderColor, Graphics.COLOR_TRANSPARENT);
            dc.drawRoundedRectangle(leftX, topY, pillW, pillH, RADIUS_BADGE);
        }
        dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(leftX + 7, topY + 3, font, label, Graphics.TEXT_JUSTIFY_LEFT);
        return pillW;
    }

    function drawProgressBar(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        w as Number,
        h as Number,
        pct as Number,
        fillColor as Number
    ) as Void {
        var r = h / 2;
        dc.setColor(COLOR_TRACK_BG, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y, w, h, r);
        if (pct > 0) {
            var fillW = (w * pct) / 100;
            if (fillW < 4) { fillW = 4; }
            if (fillW > w) { fillW = w; }
            dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(x, y, fillW, h, r);
        }
    }
}

