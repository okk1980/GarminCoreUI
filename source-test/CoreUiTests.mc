import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function testCoreThemeUiSizeAndChord(logger as Test.Logger) as Boolean {
    CoreTheme.setUiSize(CoreTheme.UI_SIZE_NORMAL);
    Test.assertEqualMessage(CoreTheme.getUiSize(), CoreTheme.UI_SIZE_NORMAL, "Expected UI_SIZE_NORMAL");
    Test.assertEqualMessage(CoreTheme.isNormalUi(), true, "isNormalUi failed");

    CoreTheme.setUiSize(CoreTheme.UI_SIZE_LARGE);
    Test.assertEqualMessage(CoreTheme.getUiSize(), CoreTheme.UI_SIZE_LARGE, "Expected UI_SIZE_LARGE");
    Test.assertEqualMessage(CoreTheme.isLargeUi(), true, "isLargeUi failed");

    CoreTheme.setUiSize(CoreTheme.UI_SIZE_XLARGE);
    Test.assertEqualMessage(CoreTheme.getUiSize(), CoreTheme.UI_SIZE_XLARGE, "Expected UI_SIZE_XLARGE");
    Test.assertEqualMessage(CoreTheme.isExtraLargeUi(), true, "isExtraLargeUi failed");

    CoreTheme.setUiSize(99);
    Test.assertEqualMessage(CoreTheme.getUiSize(), CoreTheme.UI_SIZE_NORMAL, "Expected clamped UI_SIZE_NORMAL");

    // Verify circular chord geometry at equator vs top edge (454px Fenix 8 screen)
    var eqChord = CoreTheme.getSafeChordWidth(454, 210, 244, 14);
    var topChord = CoreTheme.getSafeChordWidth(454, 30, 60, 14);
    Test.assertEqualMessage(eqChord > 400, true, "Equator chord too narrow");
    Test.assertEqualMessage(topChord < eqChord && topChord > 150, true, "Top chord invalid");
    return true;
}

(:test)
function testCoreScreenAndInputHelpers(logger as Test.Logger) as Boolean {
    Test.assertEqualMessage(CoreScreen.getScreenTier(280), CoreScreen.TIER_COMPACT, "Compact tier failed");
    Test.assertEqualMessage(CoreScreen.getScreenTier(416), CoreScreen.TIER_STANDARD, "Standard tier failed");
    Test.assertEqualMessage(CoreScreen.getScreenTier(454), CoreScreen.TIER_LARGE, "Large tier failed");

    var q1 = CoreScreen.getQuadrantBounds(1, 454, 454, 0.085f, 0.275f, 0.515f, 10);
    Test.assertEqualMessage((q1[:x] as Number) > 200, true, "Quadrant 1 X invalid");

    // 2x2 Quadrant hit-test on 454x454
    Test.assertEqualMessage(CoreInput.hitTestQuadrant2x2(100, 150, 454, 454, 0.25f, 0.82f, 0.53f), 0, "Top-left miss");
    Test.assertEqualMessage(CoreInput.hitTestQuadrant2x2(350, 150, 454, 454, 0.25f, 0.82f, 0.53f), 1, "Top-right miss");
    Test.assertEqualMessage(CoreInput.hitTestQuadrant2x2(100, 300, 454, 454, 0.25f, 0.82f, 0.53f), 2, "Bot-left miss");
    Test.assertEqualMessage(CoreInput.hitTestQuadrant2x2(350, 300, 454, 454, 0.25f, 0.82f, 0.53f), 3, "Bot-right miss");
    Test.assertEqualMessage(CoreInput.hitTestQuadrant2x2(200, 50, 454, 454, 0.25f, 0.82f, 0.53f), -1, "Out of band miss");

    // 3x4 PIN keypad grid hit-test
    Test.assertEqualMessage(CoreInput.hitTestGrid(90, 120, 3, 4, 80.0f, 110.0f, 294.0f, 276.0f), 0, "Key 1 miss");
    Test.assertEqualMessage(CoreInput.hitTestGrid(227, 360, 3, 4, 80.0f, 110.0f, 294.0f, 276.0f), 10, "Key 0 miss");
    Test.assertEqualMessage(CoreInput.hitTestGrid(10, 10, 3, 4, 80.0f, 110.0f, 294.0f, 276.0f), -1, "Outside grid miss");

    // CoreSettings baseline sync
    Application.Storage.deleteValue("test_sync_val");
    Application.Storage.deleteValue("test_sync_base");
    var synced = CoreSettings.syncNumberProp("nonexistent_prop", "test_sync_val", "test_sync_base", 1, 0, 2);
    Test.assertEqualMessage(synced, 1, "Default fallback failed");

    // CoreSettings opt-in Developer Mode toggle
    var origDev = CoreSettings.isDevModeEnabled();
    CoreSettings.setDevModeEnabled(false);
    Test.assertEqualMessage(CoreSettings.isDevModeEnabled(), false, "Dev mode should be false");
    Test.assertEqualMessage(CoreSettings.toggleDevMode(), true, "toggleDevMode should enable");
    Test.assertEqualMessage(CoreSettings.isDevModeEnabled(), true, "Dev mode should be true");
    Test.assertEqualMessage(CoreSettings.toggleDevMode(), false, "toggleDevMode should disable");
    CoreSettings.setDevModeEnabled(origDev);

    // CoreTheme canonical Time and Button font tiers resolve non-null
    Test.assertEqualMessage(CoreTheme.getFontTime(454) != null, true, "getFontTime null");
    Test.assertEqualMessage(CoreTheme.getFontButton(44) != null, true, "getFontButton null");
    return true;
}

