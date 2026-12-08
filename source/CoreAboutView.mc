import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

//! Reusable scrollable About / Version / Privacy screen configured via a Dictionary.
//! Optional opt-in 5-tap Version card developer-mode toggle:
//!   - Built-in storage mode: pass `:enableDevMode => true` (backed by `CoreSettings`, with optional `:onDevToggle` callback for haptics/UI).
//!   - Custom storage mode: pass both `:devModeGetter` and `:onDevToggle`.
class CoreAboutView extends WatchUi.View {

    public var versionCardTop as Number = -1;
    public var versionCardBottom as Number = -1;
    public var scrollOffset as Number = 0;
    public var maxScroll as Number = 0;

    hidden var _tapCount as Number = 0;
    hidden var _lastTapSec as Number = 0;

    hidden var _strHeader as String = "ABOUT APP";
    hidden var _strAppName as String = "";
    hidden var _strVerTitle as String = "VERSION";
    hidden var _strVerValue as String = "v1.0.0";
    hidden var _strVerHint as String = "";
    hidden var _strInfoTitle as String = "PRIVACY & STORAGE";
    hidden var _strInfoBody as String = "";
    hidden var _strDevOn as String = "DEV ON";
    hidden var _strDevOff as String = "DEV OFF";
    hidden var _strDismissFull as String = "< SWIPE RIGHT OR BACK";
    hidden var _strDismissShort as String = "< SWIPE / BACK";

    hidden var _enableDevMode as Boolean = false;
    hidden var _devModeGetter as (Method() as Boolean)?;
    hidden var _onDevToggle as (Method(enabled as Boolean) as Void)?;

    function initialize(config as Dictionary) {
        View.initialize();
        if (config[:header] instanceof String) { _strHeader = config[:header] as String; }
        if (config[:appName] instanceof String) { _strAppName = config[:appName] as String; }
        if (config[:versionTitle] instanceof String) { _strVerTitle = config[:versionTitle] as String; }
        if (config[:versionValue] instanceof String) { _strVerValue = config[:versionValue] as String; }
        if (config[:versionHint] instanceof String) { _strVerHint = config[:versionHint] as String; }
        if (config[:infoTitle] instanceof String) { _strInfoTitle = config[:infoTitle] as String; }
        if (config[:infoBody] instanceof String) { _strInfoBody = config[:infoBody] as String; }
        if (config[:devOnBadge] instanceof String) { _strDevOn = config[:devOnBadge] as String; }
        if (config[:devOffBadge] instanceof String) { _strDevOff = config[:devOffBadge] as String; }
        if (config[:dismissFull] instanceof String) { _strDismissFull = config[:dismissFull] as String; }
        if (config[:dismissShort] instanceof String) { _strDismissShort = config[:dismissShort] as String; }
        if (config[:enableDevMode] instanceof Boolean) { _enableDevMode = config[:enableDevMode] as Boolean; }

        var getterRaw = config[:devModeGetter];
        if (getterRaw != null) {
            _devModeGetter = getterRaw as Method() as Boolean;
        }
        var toggleRaw = config[:onDevToggle];
        if (toggleRaw != null) {
            _onDevToggle = toggleRaw as Method(enabled as Boolean) as Void;
        }
    }

    function hasDevToggle() as Boolean {
        return _enableDevMode || (_devModeGetter != null && _onDevToggle != null);
    }

    hidden function isDevModeActive() as Boolean {
        if (_devModeGetter != null) {
            return (_devModeGetter as Method() as Boolean).invoke();
        }
        return CoreSettings.isDevModeEnabled();
    }

    function scroll(delta as Number) as Boolean {
        var oldOffset = scrollOffset;
        scrollOffset += delta;
        if (scrollOffset < 0) {
            scrollOffset = 0;
        } else if (scrollOffset > maxScroll) {
            scrollOffset = maxScroll;
        }
        if (scrollOffset != oldOffset) {
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function registerVersionTap() as Void {
        if (!hasDevToggle()) {
            return;
        }
        var nowSec = Time.now().value();
        if (_lastTapSec == 0 || (nowSec - _lastTapSec) > 4) {
            _tapCount = 1;
        } else {
            _tapCount++;
        }
        _lastTapSec = nowSec;

        if (_tapCount >= 5) {
            _tapCount = 0;
            var nextState = !isDevModeActive();
            if (_devModeGetter == null) {
                CoreSettings.setDevModeEnabled(nextState);
            }
            if (_onDevToggle != null) {
                (_onDevToggle as Method(enabled as Boolean) as Void).invoke(nextState);
            }
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        var w = dc.getWidth();
        var h = dc.getHeight();
        versionCardTop = -1;
        versionCardBottom = -1;

        dc.setColor(CoreTheme.COLOR_BG, CoreTheme.COLOR_BG);
        dc.clear();

        var cardW = CoreScreen.getSafeCardWidth(w);
        var cardX = (w - cardW) / 2;
        var padLeft = 18;
        var padRight = 14;
        var maxTextW = cardW - padLeft - padRight;

        var fontTitle = CoreTheme.getFontTitle(h);
        var fontBody  = CoreTheme.getFontBody();
        var fontBadge = CoreTheme.getFontBadge();
        var titleH = dc.getFontHeight(fontTitle);
        var bodyH  = dc.getFontHeight(fontBody);
        var badgeH = dc.getFontHeight(fontBadge);

        var topStart = CoreScreen.getHeaderTopY(h);
        var curY = topStart - scrollOffset;

        // 1. Header Pill
        var pillH = CoreText.drawHeaderPill(
            dc, w, curY, _strHeader, _strHeader,
            CoreTheme.COLOR_CARD_BG, CoreTheme.COLOR_AMBER_GOLD, CoreTheme.COLOR_TEXT_PRIMARY
        );
        curY += pillH + 12;

        // 2. App Name Card
        if (_strAppName.length() > 0) {
            var nameLines = CoreText.wrapText(dc, _strAppName, fontTitle, maxTextW);
            var appCardH = 10 + (nameLines.size() * (titleH + 2)) + 10;
            if (curY + appCardH > 0 && curY < h) {
                dc.setColor(CoreTheme.COLOR_CARD_BG, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(cardX, curY, cardW, appCardH, CoreTheme.RADIUS_CARD);
                dc.setColor(CoreTheme.COLOR_CARD_BORDER, Graphics.COLOR_TRANSPARENT);
                dc.drawRoundedRectangle(cardX, curY, cardW, appCardH, CoreTheme.RADIUS_CARD);

                dc.setColor(CoreTheme.getAccent(), Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(cardX + 6, curY + 6, 5, appCardH - 12, 2);

                var nameY = curY + 10;
                dc.setColor(CoreTheme.COLOR_TEXT_PRIMARY, Graphics.COLOR_TRANSPARENT);
                for (var i = 0; i < nameLines.size(); i++) {
                    dc.drawText(cardX + padLeft, nameY, fontTitle, nameLines[i], Graphics.TEXT_JUSTIFY_LEFT);
                    nameY += titleH + 2;
                }
            }
            curY += appCardH + 10;
        }

        // 3. Version Card (optional 5-tap Dev Mode)
        var devSupport = hasDevToggle();
        var devEnabled = devSupport ? isDevModeActive() : false;
        var hintLines = (_strVerHint.length() > 0)
            ? CoreText.wrapText(dc, _strVerHint, fontBody, maxTextW)
            : ([] as Array<String>);
        var verPadY = 10;
        var hintBlockH = (hintLines.size() > 0) ? (4 + (hintLines.size() * (bodyH + 2))) : 0;
        var verCardH = verPadY + badgeH + 6 + titleH + hintBlockH + verPadY;
        versionCardTop = curY;
        versionCardBottom = curY + verCardH;

        if (curY + verCardH > 0 && curY < h) {
            var verAccent = devEnabled ? CoreTheme.COLOR_EMERALD : CoreTheme.COLOR_AMBER_GOLD;
            var verBorder = (_tapCount > 0) ? CoreTheme.COLOR_AMBER_GOLD : CoreTheme.COLOR_CARD_BORDER;

            dc.setColor(CoreTheme.COLOR_CARD_BG, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cardX, curY, cardW, verCardH, CoreTheme.RADIUS_CARD);
            dc.setColor(verBorder, Graphics.COLOR_TRANSPARENT);
            dc.drawRoundedRectangle(cardX, curY, cardW, verCardH, CoreTheme.RADIUS_CARD);

            dc.setColor(verAccent, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(cardX + 6, curY + 6, 5, verCardH - 12, 2);

            var rowY = curY + verPadY;
            var titleMaxW = maxTextW;

            if (devSupport) {
                var devBadgeLabel = devEnabled ? _strDevOn : _strDevOff;
                var devBadgeBg = devEnabled ? 0x10261A : CoreTheme.COLOR_TRACK_BG;
                var devBadgeFg = devEnabled ? CoreTheme.COLOR_EMERALD : CoreTheme.COLOR_TEXT_DIM;
                var badgeW = dc.getTextWidthInPixels(devBadgeLabel, fontBadge) + 12;
                var badgePillH = badgeH + 4;
                var badgeX = cardX + cardW - padRight - badgeW;

                dc.setColor(devBadgeBg, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(badgeX, rowY - 1, badgeW, badgePillH, CoreTheme.RADIUS_BADGE);
                dc.setColor(devBadgeFg, Graphics.COLOR_TRANSPARENT);
                dc.drawText(badgeX + (badgeW / 2), rowY + 1, fontBadge, devBadgeLabel, Graphics.TEXT_JUSTIFY_CENTER);
                titleMaxW = maxTextW - badgeW - 6;
            }

            if (titleMaxW > 30) {
                dc.setColor(verAccent, Graphics.COLOR_TRANSPARENT);
                dc.drawText(
                    cardX + padLeft, rowY, fontBadge,
                    CoreTheme.truncateText(dc, _strVerTitle, fontBadge, titleMaxW),
                    Graphics.TEXT_JUSTIFY_LEFT
                );
            }
            rowY += badgeH + 6;

            dc.setColor(CoreTheme.COLOR_TEXT_PRIMARY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cardX + padLeft, rowY, fontTitle, _strVerValue, Graphics.TEXT_JUSTIFY_LEFT);
            if (devSupport && _tapCount > 0 && _tapCount < 5) {
                var dotStep = 10;
                var dotsStartX = cardX + cardW - padRight - (5 * dotStep) + 4;
                var dotY = rowY + (titleH / 2);
                for (var d = 0; d < 5; d++) {
                    dc.setColor((d < _tapCount) ? CoreTheme.COLOR_AMBER_GOLD : CoreTheme.COLOR_TRACK_BG, Graphics.COLOR_TRANSPARENT);
                    dc.fillCircle(dotsStartX + (d * dotStep), dotY, 3);
                }
            }
            rowY += titleH + 4;

            dc.setColor(CoreTheme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
            for (var hl = 0; hl < hintLines.size(); hl++) {
                dc.drawText(cardX + padLeft, rowY, fontBody, hintLines[hl], Graphics.TEXT_JUSTIFY_LEFT);
                rowY += bodyH + 2;
            }
        }
        curY += verCardH + 10;

        // 4. Privacy / Info Card
        if (_strInfoBody.length() > 0) {
            var infoLines = CoreText.wrapText(dc, _strInfoBody, fontBody, maxTextW);
            var stCardH = 10 + badgeH + 4 + (infoLines.size() * (bodyH + 2)) + 10;
            if (curY + stCardH > 0 && curY < h) {
                dc.setColor(CoreTheme.COLOR_CARD_BG, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(cardX, curY, cardW, stCardH, CoreTheme.RADIUS_CARD);
                dc.setColor(CoreTheme.COLOR_CARD_BORDER, Graphics.COLOR_TRANSPARENT);
                dc.drawRoundedRectangle(cardX, curY, cardW, stCardH, CoreTheme.RADIUS_CARD);

                var stY = curY + 10;
                dc.setColor(CoreTheme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
                dc.drawText(
                    cardX + padLeft, stY, fontBadge,
                    CoreTheme.truncateText(dc, _strInfoTitle, fontBadge, maxTextW),
                    Graphics.TEXT_JUSTIFY_LEFT
                );
                stY += badgeH + 4;

                dc.setColor(CoreTheme.COLOR_TEXT_PRIMARY, Graphics.COLOR_TRANSPARENT);
                for (var s = 0; s < infoLines.size(); s++) {
                    dc.drawText(cardX + padLeft, stY, fontBody, infoLines[s], Graphics.TEXT_JUSTIFY_LEFT);
                    stY += bodyH + 2;
                }
            }
            curY += stCardH + 12;
        }

        curY = CoreText.drawDismissHint(dc, w, h, curY, cardW, _strDismissFull, _strDismissShort) + 14;

        var totalContentH = curY + scrollOffset;
        var limit = totalContentH - (h * 0.68).toNumber();
        maxScroll = (limit > 0) ? limit : 0;
        if (scrollOffset > maxScroll) {
            scrollOffset = maxScroll;
        }

        CoreText.drawScrollIndicator(dc, w, h, scrollOffset, maxScroll, h, totalContentH);
    }
}

class CoreAboutDelegate extends WatchUi.BehaviorDelegate {
    hidden var _viewRef as Lang.WeakReference;
    hidden var _dragTracker as DragScrollTracker = new DragScrollTracker();

    function initialize(view as CoreAboutView) {
        BehaviorDelegate.initialize();
        _viewRef = view.weak();
    }

    hidden function getAboutView() as CoreAboutView? {
        if (_viewRef.stillAlive()) {
            var v = _viewRef.get();
            if (v instanceof CoreAboutView) {
                return v as CoreAboutView;
            }
        }
        return null;
    }

    function onSelect() as Boolean {
        return false;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onNextPage() as Boolean {
        var view = getAboutView();
        return (view != null) ? (view as CoreAboutView).scroll(110) : false;
    }

    function onPreviousPage() as Boolean {
        var view = getAboutView();
        return (view != null) ? (view as CoreAboutView).scroll(-110) : false;
    }

    function onDrag(dragEvent as WatchUi.DragEvent) as Boolean {
        var view = getAboutView();
        if (view == null || !_dragTracker.processDrag(dragEvent)) {
            return false;
        }
        if (_dragTracker.lastDelta != 0) {
            return (view as CoreAboutView).scroll(_dragTracker.lastDelta);
        }
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        var view = getAboutView();
        if (view == null) {
            return false;
        }
        var v = view as CoreAboutView;
        if (v.versionCardTop < 0 || !v.hasDevToggle()) {
            return false;
        }
        var y = clickEvent.getCoordinates()[1];
        if (y >= (v.versionCardTop - 6) && y <= (v.versionCardBottom + 6)) {
            v.registerVersionTap();
            return true;
        }
        return false;
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_START) {
            var view = getAboutView();
            if (view != null && (view as CoreAboutView).hasDevToggle()) {
                (view as CoreAboutView).registerVersionTap();
                return true;
            }
            return false;
        } else if (key == WatchUi.KEY_ESC) {
            return onBack();
        }
        return false;
    }
}

