using Toybox.Application;

class CountdownTimerApp extends Application.AppBase {

    hidden var mView;

    function initialize() {
        AppBase.initialize();
    }

    // Return the main view and its input delegate.
    function getInitialView() {
        mView = new CountdownTimerView();
        return [ mView, new CountdownTimerDelegate(mView) ];
    }

    // Release active timers when the user exits the app.
    function onStop(state) {
        if (mView != null) {
            mView.onExit();
        }
    }
}