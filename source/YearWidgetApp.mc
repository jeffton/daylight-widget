import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class YearWidgetApp extends Application.AppBase {
  var model as Model?;
  var viewLoop as WatchUi.ViewLoop?;
  var viewLoopDelegate as YearWidgetViewLoopDelegate?;
  var viewLoopFactory as YearWidgetViewLoopFactory?;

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

    if (WatchUi has :ViewLoop) {
      ensureViewLoop();
      if (viewLoop != null && viewLoopDelegate != null) {
        return [viewLoop, viewLoopDelegate];
      }
    }

    return [new YearView(model)];
  }

  // function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
  //   return [new YearGlanceView()];
  // }

  private function ensureModel() as Void {
    if (model == null) {
      model = ModelFactory.buildModel();
      if (viewLoopFactory != null) {
        viewLoopFactory.setModel(model);
      }
    }
  }

  private function ensureViewLoop() as Void {
    if (model == null) {
      return;
    }

    if (viewLoopFactory == null) {
      viewLoopFactory = new YearWidgetViewLoopFactory(model);
    } else {
      viewLoopFactory.setModel(model);
    }

    if (viewLoop == null) {
      viewLoop = new WatchUi.ViewLoop(
        viewLoopFactory,
        {
          :page => 0,
          :wrap => true
        }
      );
    }

    if (viewLoopDelegate == null) {
      viewLoopDelegate = new YearWidgetViewLoopDelegate(viewLoop);
    }
  }
}

function getApp() as YearWidgetApp {
  return Application.getApp() as YearWidgetApp;
}

class YearWidgetViewLoopFactory extends WatchUi.ViewLoopFactory {
  private const NUM_VIEWS = 2;
  var model as Model?;

  function initialize(model as Model?) {
    ViewLoopFactory.initialize();
    self.model = model;
  }

  function getView(page as Number) as [ViewLoopFactory.Views] or [ViewLoopFactory.Views, ViewLoopFactory.Delegates] {
    var normalized = page % NUM_VIEWS;
    if (normalized < 0) {
      normalized += NUM_VIEWS;
    }
    if (normalized == 0) {
      return [new YearView(model), new YearWidgetPageDelegate()];
    }
    return [new SunView(model), new YearWidgetPageDelegate()];
  }

  function getSize() {
    return NUM_VIEWS;
  }

  function setModel(model as Model?) as Void {
    self.model = model;
  }
}

class YearWidgetViewLoopDelegate extends WatchUi.ViewLoopDelegate {
  var loop as WatchUi.ViewLoop;

  function initialize(viewLoop as WatchUi.ViewLoop) {
    ViewLoopDelegate.initialize(viewLoop);
    loop = viewLoop;
  }

  function onNextView() as Boolean {
    loop.changeView(WatchUi.ViewLoop.DIRECTION_NEXT);
    return true;
  }

  function onPreviousView() as Boolean {
    loop.changeView(WatchUi.ViewLoop.DIRECTION_PREVIOUS);
    return true;
  }
}

class YearWidgetPageDelegate extends WatchUi.BehaviorDelegate {
  function initialize() {
    BehaviorDelegate.initialize();
  }
}
