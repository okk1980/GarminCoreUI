import Toybox.Lang;
import Toybox.WatchUi;

//! Shared 1:1 vertical drag tracker for scrollable foreground views.
class DragScrollTracker {
    hidden var _lastY as Number = -1;
    public var lastDelta as Number = 0;

    function initialize() {
    }

    function processDrag(dragEvent as WatchUi.DragEvent) as Boolean {
        lastDelta = 0;
        var coords = dragEvent.getCoordinates();
        var y = coords[1];

        if (dragEvent has :getType) {
            var type = dragEvent.getType();
            if (type == WatchUi.DRAG_TYPE_START) {
                _lastY = y;
                return true;
            } else if (type == WatchUi.DRAG_TYPE_CONTINUE) {
                if (_lastY >= 0) {
                    lastDelta = _lastY - y;
                }
                _lastY = y;
                return true;
            } else if (type == WatchUi.DRAG_TYPE_STOP) {
                _lastY = -1;
                return true;
            }
            return false;
        }

        if (_lastY >= 0) {
            lastDelta = _lastY - y;
        }
        _lastY = y;
        return true;
    }
}

//! Pure touch coordinate hit-testing helpers for round AMOLED screens.
module CoreInput {

    //! Returns quadrant index 0..3 inside vertical band [minYRatio, maxYRatio], or -1 if outside.
    function hitTestQuadrant2x2(
        x as Number,
        y as Number,
        w as Number,
        h as Number,
        minYRatio as Float,
        maxYRatio as Float,
        midYRatio as Float
    ) as Number {
        if (y < (h * minYRatio) || y > (h * maxYRatio)) {
            return -1;
        }
        var col = (x < (w / 2)) ? 0 : 1;
        var row = (y < (h * midYRatio)) ? 0 : 1;
        return (row * 2) + col;
    }

    //! Returns 0-based grid index inside rectangular region [left..left+totalW, top..top+totalH], or -1 if outside.
    function hitTestGrid(
        x as Number,
        y as Number,
        cols as Number,
        rows as Number,
        left as Float,
        top as Float,
        totalW as Float,
        totalH as Float
    ) as Number {
        if (x < left || x > (left + totalW) || y < top || y > (top + totalH)) {
            return -1;
        }
        var col = (((x - left) * cols.toFloat()) / totalW).toNumber();
        var row = (((y - top) * rows.toFloat()) / totalH).toNumber();
        if (col < 0) { col = 0; }
        if (col >= cols) { col = cols - 1; }
        if (row < 0) { row = 0; }
        if (row >= rows) { row = rows - 1; }
        return (row * cols) + col;
    }

    function hitTestYBand(y as Number, h as Number, minRatio as Float, maxRatio as Float) as Boolean {
        return y >= (h * minRatio) && y <= (h * maxRatio);
    }

    function hitTestRect(x as Number, y as Number, rx as Number, ry as Number, rw as Number, rh as Number) as Boolean {
        return x >= rx && x <= (rx + rw) && y >= ry && y <= (ry + rh);
    }
}

