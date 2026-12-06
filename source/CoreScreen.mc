import Toybox.Lang;

//! Screen size tier classification and round-display layout geometry helpers.
module CoreScreen {

    public const TIER_COMPACT  = 0; // < 400px (e.g. 260/280/390px)
    public const TIER_STANDARD = 1; // 400..449px (e.g. 416px)
    public const TIER_LARGE    = 2; // >= 450px (e.g. 454px)

    function getScreenTier(screenD as Number) as Number {
        if (screenD >= 450) {
            return TIER_LARGE;
        }
        if (screenD >= 400) {
            return TIER_STANDARD;
        }
        return TIER_COMPACT;
    }

    function getSafeCardWidth(screenW as Number) as Number {
        return (screenW * 0.78).toNumber();
    }

    function getHeaderTopY(screenH as Number) as Number {
        var y = (screenH * 0.068).toNumber();
        return (y < 22) ? 22 : y;
    }

    function getQuadrantBounds(
        idx as Number,
        w as Number,
        h as Number,
        leftRatio as Float,
        topRatio as Float,
        gridHRatio as Float,
        gap as Number
    ) as Dictionary {
        return getGridCellBounds(
            idx,
            2,
            2,
            (w * leftRatio).toNumber(),
            (h * topRatio).toNumber(),
            w - ((w * leftRatio).toNumber() * 2),
            (h * gridHRatio).toNumber(),
            gap,
            gap
        );
    }

    function getGridCellBounds(
        idx as Number,
        cols as Number,
        rows as Number,
        left as Number,
        top as Number,
        totalW as Number,
        totalH as Number,
        colGap as Number,
        rowGap as Number
    ) as Dictionary {
        var cellW = (totalW - (colGap * (cols - 1))) / cols;
        var cellH = (totalH - (rowGap * (rows - 1))) / rows;
        var col = idx % cols;
        var row = idx / cols;
        return {
            :x => left + (col * (cellW + colGap)),
            :y => top + (row * (cellH + rowGap)),
            :w => cellW,
            :h => cellH
        };
    }
}

