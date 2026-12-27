using Toybox.Attention;
using Toybox.Graphics;
using Toybox.Timer;
using Toybox.WatchUi;

// Draws the countdown and owns its state and repeating one-second timer.
class CountdownTimerView extends WatchUi.View {

    const STATE_STOPPED = 0;
    const STATE_RUNNING = 1;
    const STATE_PAUSED = 2;

    hidden const DEFAULT_SECONDS = 60;
    hidden const MIN_SECONDS = 10;
    hidden const MAX_SECONDS = 600;

    hidden var mState = STATE_STOPPED;
    hidden var mDurationSeconds = DEFAULT_SECONDS;
    hidden var mSecondsRemaining = DEFAULT_SECONDS;
    hidden var mTickTimer;

    function initialize() {
        View.initialize();
        mTickTimer = new Timer.Timer();
    }

    // Hide/show is the Watch App lifecycle for leaving and re-entering the view.
    function onHide() {
        stopTickTimer();
    }

    function onShow() {
        if (mState == STATE_RUNNING) {
            startTickTimer();
        }
    }

    // Render the state and centered M:SS countdown.
    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var stateText;
        var stateColor;
        if (mState == STATE_RUNNING) {
            stateText = "RUNNING";
            stateColor = Graphics.COLOR_GREEN;
        } else if (mState == STATE_PAUSED) {
            stateText = "PAUSED";
            stateColor = Graphics.COLOR_ORANGE;
        } else {
            stateText = "STOPPED";
            stateColor = Graphics.COLOR_BLUE;
        }

        dc.setColor(stateColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            width / 2,
            height * 20 / 100,
            Graphics.FONT_SMALL,
            stateText,
            Graphics.TEXT_JUSTIFY_CENTER
        );

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            width / 2,
            height / 2,
            Graphics.FONT_NUMBER_MILD,
            formatTime(mSecondsRemaining),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
        );

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        var hint;
        if (mState == STATE_STOPPED) {
            hint = "UP/DN adjust  START go";
        } else if (mState == STATE_RUNNING) {
            hint = "START pause  HOLD reset";
        } else {
            hint = "START resume";
        }
        dc.drawText(
            width / 2,
            height * 85 / 100,
            Graphics.FONT_XTINY,
            hint,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }

    // AppBase calls this during shutdown; timers must not outlive the app.
    function onExit() {
        stopTickTimer();
    }

    hidden function formatTime(totalSeconds) {
        var minutes = totalSeconds / 60;
        var seconds = totalSeconds % 60;
        var secondsText = seconds < 10 ? "0" + seconds : seconds.toString();
        return minutes.toString() + ":" + secondsText;
    }

    function getState() {
        return mState;
    }

    function isRunning() {
        return mState == STATE_RUNNING;
    }

    // Presets can be adjusted while stopped or paused, never while running.
    function adjustTime(delta) {
        if (mState == STATE_RUNNING) {
            return;
        }

        var newValue = mSecondsRemaining + delta;
        if (newValue < MIN_SECONDS) {
            newValue = MIN_SECONDS;
        } else if (newValue > MAX_SECONDS) {
            newValue = MAX_SECONDS;
        }
        mDurationSeconds = newValue;
        mSecondsRemaining = newValue;
        WatchUi.requestUpdate();
    }

    function startCountdown() {
        if (mState == STATE_STOPPED) {
            mSecondsRemaining = mDurationSeconds;
        }
        mState = STATE_RUNNING;
        startTickTimer();
        WatchUi.requestUpdate();
    }

    function pauseCountdown() {
        mState = STATE_PAUSED;
        stopTickTimer();
        WatchUi.requestUpdate();
    }

    // Reset and continue without interrupting the active countdown.
    function resetAndContinue() {
        mSecondsRemaining = mDurationSeconds;
        if (mState != STATE_RUNNING) {
            mState = STATE_RUNNING;
            startTickTimer();
        }
        WatchUi.requestUpdate();
    }

    hidden function startTickTimer() {
        stopTickTimer();
        mTickTimer.start(method(:onTick), 1000, true);
    }

    hidden function stopTickTimer() {
        mTickTimer.stop();
    }

    function onTick() as Void {
        if (mState != STATE_RUNNING) {
            return;
        }

        if (mSecondsRemaining > 0) {
            mSecondsRemaining--;
        }

        if (mSecondsRemaining == 2 || mSecondsRemaining == 1) {
            playShortBuzz();
        } else if (mSecondsRemaining == 0) {
            playLongBuzz();
            mSecondsRemaining = mDurationSeconds;
        }

        WatchUi.requestUpdate();
    }

    // A brief, low-duty vibration marks each of the final two seconds.
    hidden function playShortBuzz() {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 100)]);
        }
    }

    // The longer completion vibration is followed by the next countdown.
    hidden function playLongBuzz() {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 500)]);
        }
    }
}
