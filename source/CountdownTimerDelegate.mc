using Toybox.Timer;
using Toybox.WatchUi;

// Maps physical keys to timer controls and distinguishes a START hold from a tap.
class CountdownTimerDelegate extends WatchUi.BehaviorDelegate {

    hidden const HOLD_THRESHOLD_MS = 800;

    hidden var mView;
    hidden var mHoldTimer;
    hidden var mLongPressHandled = false;

    function initialize(view) {
        BehaviorDelegate.initialize();
        mView = view;
        mHoldTimer = new Timer.Timer();
    }

    // UP and DOWN change the preset in ten-second steps.
    function onKey(keyEvent) {
        var key = keyEvent.getKey();
        if (key == WatchUi.KEY_UP) {
            mView.adjustTime(10);
            return true;
        } else if (key == WatchUi.KEY_DOWN) {
            mView.adjustTime(-10);
            return true;
        } else if (isStartKey(key)) {
            // START is handled by the key-down/key-up callbacks below.
            return true;
        }

        return false;
    }

    // Begin long-press detection only while the countdown is running.
    function onKeyPressed(keyEvent) {
        if (!isStartKey(keyEvent.getKey())) {
            return false;
        }

        mLongPressHandled = false;
        if (mView.isRunning()) {
            mHoldTimer.start(method(:onHoldThreshold), HOLD_THRESHOLD_MS, false);
        }
        return true;
    }

    // A short START tap toggles running/paused; a completed hold has already reset.
    function onKeyReleased(keyEvent) {
        if (!isStartKey(keyEvent.getKey())) {
            return false;
        }

        mHoldTimer.stop();
        if (!mLongPressHandled) {
            handleShortStart();
        }
        return true;
    }

    // Some devices report the physical START/STOP key as KEY_ENTER.
    hidden function isStartKey(key) {
        return key == WatchUi.KEY_START || key == WatchUi.KEY_ENTER;
    }

    function onHoldThreshold() as Void {
        if (mView.isRunning()) {
            mLongPressHandled = true;
            mView.resetAndContinue();
        }
    }

    hidden function handleShortStart() {
        if (mView.isRunning()) {
            mView.pauseCountdown();
        } else {
            mView.startCountdown();
        }
    }
}
