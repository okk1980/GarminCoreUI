import Toybox.Graphics;
import Toybox.Lang;

//! Foreground text-wrapping, round header pill, scroll thumb, and dismissal cue helpers.
module CoreText {

    function breakLongWord(
        dc as Graphics.Dc,
        word as String,
        font as Graphics.FontType,
        maxWidth as Number
    ) as Array<String> {
        var chunks = [] as Array<String>;
        if (word.length() == 0) {
            return chunks;
        }
        if (maxWidth <= 0 || dc.getTextWidthInPixels(word, font) <= maxWidth) {
            chunks.add(word);
            return chunks;
        }
        var cur = "";
        for (var i = 0; i < word.length(); i++) {
            var ch = word.substring(i, i + 1);
            if (ch == null) { continue; }
            if (cur.length() > 0 && dc.getTextWidthInPixels(cur + ch, font) > maxWidth) {
                chunks.add(cur);
                cur = ch;
            } else {
                cur += ch;
            }
        }
        if (cur.length() > 0) {
            chunks.add(cur);
        }
        return chunks;
    }

    function wrapText(
        dc as Graphics.Dc,
        text as String,
        font as Graphics.FontType,
        maxWidth as Number
    ) as Array<String> {
        return wrapTextAtY(dc, text, font, maxWidth, 0, 0, 0, false, 14);
    }

    function _resolveLineMaxWidth(
        fallbackWidth as Number,
        screenD as Number,
        lineY as Number,
        lineH as Number,
        useChord as Boolean,
        margin as Number
    ) as Number {
        var maxW = fallbackWidth;
        if (useChord) {
            var chordW = CoreTheme.getSafeChordWidth(screenD, lineY, lineY + lineH, margin);
            if (chordW > 0 && (fallbackWidth <= 0 || chordW < fallbackWidth)) {
                maxW = chordW;
            }
        }
        if (maxW < 72) {
            maxW = 72;
        }
        return maxW;
    }

    //! Wraps text into lines, optionally tapering each line's width to the circular bezel chord at lineY.
    function wrapTextAtY(
        dc as Graphics.Dc,
        text as String,
        font as Graphics.FontType,
        fallbackWidth as Number,
        screenD as Number,
        startY as Number,
        lineH as Number,
        useChord as Boolean,
        margin as Number
    ) as Array<String> {
        var result = [] as Array<String>;
        if (text.length() == 0) {
            return result;
        }

        var words = [] as Array<String>;
        var currentWord = "";
        for (var i = 0; i < text.length(); i++) {
            var ch = text.substring(i, i + 1);
            if (ch != null && ch.equals(" ")) {
                if (currentWord.length() > 0) {
                    words.add(currentWord);
                    currentWord = "";
                }
            } else if (ch != null) {
                currentWord += ch;
            }
        }
        if (currentWord.length() > 0) {
            words.add(currentWord);
        }

        var currentLine = "";
        for (var w = 0; w < words.size(); w++) {
            var lineY = startY + (result.size() * lineH);
            var maxW = _resolveLineMaxWidth(fallbackWidth, screenD, lineY, lineH, useChord, margin);

            var subWords = breakLongWord(dc, words[w], font, maxW);
            for (var s = 0; s < subWords.size(); s++) {
                var tok = subWords[s];
                var testLine = (currentLine.length() == 0) ? tok : (currentLine + " " + tok);
                if (dc.getTextWidthInPixels(testLine, font) <= maxW) {
                    currentLine = testLine;
                } else {
                    if (currentLine.length() > 0) {
                        result.add(currentLine);
                        lineY = startY + (result.size() * lineH);
                        maxW = _resolveLineMaxWidth(fallbackWidth, screenD, lineY, lineH, useChord, margin);
                    }
                    currentLine = tok;
                }
            }
        }
        if (currentLine.length() > 0) {
            result.add(currentLine);
        }
        return result;
    }

    function drawHeaderPill(
        dc as Graphics.Dc,
        screenW as Number,
        topY as Number,
        label as String,
        fallbackLabel as String,
        fillColor as Number,
        borderColor as Number,
        textColor as Number
    ) as Number {
        var fontBadge = CoreTheme.getFontBadge();
        var badgeH = dc.getFontHeight(fontBadge);
        var pillH = badgeH + 6;
        var safeChord = CoreTheme.getSafeChordWidth(screenW, topY, topY + pillH, 14);
        var maxPillW = (safeChord > 80) ? safeChord : ((screenW * 0.80).toNumber());
        var chosen = label;
        if (fallbackLabel.length() > 0 && dc.getTextWidthInPixels(chosen, fontBadge) > (maxPillW - 20)) {
            chosen = fallbackLabel;
        }
        chosen = CoreTheme.truncateText(dc, chosen, fontBadge, maxPillW - 20);
        var pillW = dc.getTextWidthInPixels(chosen, fontBadge) + 22;
        var pillX = (screenW - pillW) / 2;

        dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(pillX, topY, pillW, pillH, pillH / 2);

        dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(screenW / 2, topY + 3, fontBadge, chosen, Graphics.TEXT_JUSTIFY_CENTER);
        return pillH;
    }

    function drawDismissHint(
        dc as Graphics.Dc,
        w as Number,
        h as Number,
        y as Number,
        maxW as Number,
        hintFull as String,
        hintShort as String
    ) as Number {
        var font = CoreTheme.getFontBadge();
        var fontH = dc.getFontHeight(font);
        if (y + fontH > 0 && y < h) {
            var chordW = CoreTheme.getSafeChordWidth(w, y, y + fontH, 14);
            var limitW = (chordW > 0 && chordW < maxW) ? chordW : maxW;
            var label = hintFull;
            if (hintShort.length() > 0 && dc.getTextWidthInPixels(label, font) > limitW) {
                label = hintShort;
            }
            label = CoreTheme.truncateText(dc, label, font, limitW);
            dc.setColor(CoreTheme.COLOR_TEXT_DIM, Graphics.COLOR_TRANSPARENT);
            dc.drawText(w / 2, y, font, label, Graphics.TEXT_JUSTIFY_CENTER);
        }
        return y + fontH;
    }

    function drawScrollIndicator(
        dc as Graphics.Dc,
        w as Number,
        h as Number,
        scrollOffset as Number,
        maxScroll as Number,
        visibleH as Number,
        totalContentH as Number
    ) as Void {
        if (maxScroll <= 0 || totalContentH <= 0) {
            return;
        }
        var barAreaH = (h * 0.34).toNumber();
        var barStartY = (h * 0.33).toNumber();
        var thumbH = (barAreaH * (visibleH.toFloat() / totalContentH.toFloat())).toNumber();
        if (thumbH < 12) { thumbH = 12; }
        if (thumbH > barAreaH) { thumbH = barAreaH; }

        var progress = scrollOffset.toFloat() / maxScroll.toFloat();
        if (progress < 0.0f) { progress = 0.0f; }
        else if (progress > 1.0f) { progress = 1.0f; }
        var thumbY = barStartY + ((barAreaH - thumbH) * progress).toNumber();

        dc.setColor(0x3B465E, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(w - 5, thumbY, 3, thumbH, 1);
    }

    //! Draws a subtle 2px accent focus ring around the currently highlighted 5-button item.
    function drawFocusRing(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        w as Number,
        h as Number,
        radius as Number,
        color as Number
    ) as Void {
        if (dc has :setPenWidth) {
            dc.setPenWidth(2);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y, w, h, radius);
        if (dc has :setPenWidth) {
            dc.setPenWidth(1);
        }
    }
}

