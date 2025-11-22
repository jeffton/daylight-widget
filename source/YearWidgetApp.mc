import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;

(:glance)
class YearWidgetApp extends Application.AppBase {
  var compassModel as CompassModel?;
  var yearModel as YearModel?;
  var isGlanceMode as Boolean = false;

  function initialize() {
    AppBase.initialize();
    var deviceSettings = System.getDeviceSettings();
    isGlanceMode = deviceSettings.isGlanceModeEnabled;
    if (!isGlanceMode) {
      loadModels();
    }
  }

  // onStart() is called on application start up
  function onStart(state as Dictionary?) as Void {}

  // onStop() is called when your application is exiting
  function onStop(state as Dictionary?) as Void {}

  // Return the initial view of your application here
  function getInitialView() as [Views] or [Views, InputDelegates] {
    if (isGlanceMode) {
      return [new SunGlanceView()];
    }
    ensureModels();

    return [new SunView(compassModel, yearModel)];
  }

  function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
    return [new SunGlanceView()];
  }

  private function ensureModels() as Void {
    if (isGlanceMode) {
      return;
    }
    if (compassModel != null && yearModel != null) {
      return;
    }
    loadModels();
  }

  private function loadModels() as Void {
    var models = ModelFactory.buildModels();
    if (models == null) {
      return;
    }
    compassModel = models.compassModel;
    yearModel = models.yearModel;
  }
}

function getApp() as YearWidgetApp {
  return Application.getApp() as YearWidgetApp;
}
