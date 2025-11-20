import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class YearWidgetApp extends Application.AppBase {
  var model as Model?;

  function initialize() {
    AppBase.initialize();
    model = ModelFactory.buildModel();
  }

  // onStart() is called on application start up
  function onStart(state as Dictionary?) as Void {}

  // onStop() is called when your application is exiting
  function onStop(state as Dictionary?) as Void {}

  // Return the initial view of your application here
  function getInitialView() as [Views] or [Views, InputDelegates] {
    ensureModel();

    return [new SunView(model)];
  }

  // function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
  //   return [new YearGlanceView()];
  // }

  private function ensureModel() as Void {
    if (model == null) {
      model = ModelFactory.buildModel();
    }
  }
}

function getApp() as YearWidgetApp {
  return Application.getApp() as YearWidgetApp;
}
