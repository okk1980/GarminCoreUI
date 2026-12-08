import Toybox.Application;
import Toybox.Lang;

//! Reusable Properties -> Storage baseline synchronization helpers so Connect IQ Mobile edits
//! sync into runtime state without clobbering unchanged on-watch menu toggles.
module CoreSettings {

    public const STORAGE_KEY_DEV_MODE = "core_dev_mode";

    //! Returns whether opt-in Developer Mode is currently enabled in persistent Storage.
    function isDevModeEnabled() as Boolean {
        if (Application.Storage has :getValue) {
            var raw = Application.Storage.getValue(STORAGE_KEY_DEV_MODE);
            if (raw instanceof Boolean) {
                return raw as Boolean;
            }
        }
        return false;
    }

    //! Persists the opt-in Developer Mode state in Storage.
    function setDevModeEnabled(enabled as Boolean) as Void {
        if (Application.Storage has :setValue) {
            Application.Storage.setValue(STORAGE_KEY_DEV_MODE, enabled);
        }
    }

    //! Toggles Developer Mode in Storage and returns the new enabled state.
    function toggleDevMode() as Boolean {
        var next = !isDevModeEnabled();
        setDevModeEnabled(next);
        return next;
    }

    function syncNumberProp(
        propKey as String,
        storageKey as String,
        baseKey as String,
        defaultVal as Number,
        minVal as Number,
        maxVal as Number
    ) as Number {
        var resolved = defaultVal;
        var hasProp = false;
        try {
            var raw = Application.Properties.getValue(propKey);
            if (raw != null && raw instanceof Number) {
                resolved = raw as Number;
                if (resolved < minVal) { resolved = minVal; }
                if (resolved > maxVal) { resolved = maxVal; }
                hasProp = true;
            }
        } catch (ex) {
            hasProp = false;
        }

        var existingObj = Application.Storage.getValue(storageKey);
        var existing = (existingObj instanceof Number) ? (existingObj as Number) : defaultVal;

        if (!hasProp) {
            return existing;
        }

        var baseObj = Application.Storage.getValue(baseKey);
        if (!(baseObj instanceof Number)) {
            Application.Storage.setValue(baseKey, resolved);
            if (existingObj == null) {
                Application.Storage.setValue(storageKey, resolved);
                return resolved;
            }
            return existing;
        }

        if ((baseObj as Number) != resolved) {
            Application.Storage.setValue(baseKey, resolved);
            Application.Storage.setValue(storageKey, resolved);
            return resolved;
        }

        return existing;
    }

    function syncBoolProp(
        propKey as String,
        storageKey as String,
        baseKey as String,
        defaultVal as Boolean
    ) as Boolean {
        var resolved = defaultVal;
        var hasProp = false;
        try {
            var raw = Application.Properties.getValue(propKey);
            if (raw != null && raw instanceof Boolean) {
                resolved = raw as Boolean;
                hasProp = true;
            }
        } catch (ex) {
            hasProp = false;
        }

        var existingObj = Application.Storage.getValue(storageKey);
        var existing = (existingObj instanceof Boolean) ? (existingObj as Boolean) : defaultVal;

        if (!hasProp) {
            return existing;
        }

        var baseObj = Application.Storage.getValue(baseKey);
        if (!(baseObj instanceof Boolean)) {
            Application.Storage.setValue(baseKey, resolved);
            if (existingObj == null) {
                Application.Storage.setValue(storageKey, resolved);
                return resolved;
            }
            return existing;
        }

        if ((baseObj as Boolean) != resolved) {
            Application.Storage.setValue(baseKey, resolved);
            Application.Storage.setValue(storageKey, resolved);
            return resolved;
        }

        return existing;
    }
}

