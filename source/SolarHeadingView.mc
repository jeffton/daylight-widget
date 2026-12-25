import Toybox.Activity;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Timer;
import Toybox.WatchUi;

class SolarHeadingView extends WatchUi.View {

  protected var compassHeading as Float = 0.0f;
  private var hasHeading as Boolean = false;
  private var headingTimer as Timer.Timer?;

  function initialize() {
    View.initialize();
  }

  function onShow() as Void {
    View.onShow();
    if (headingTimer == null) {
      var timer = new Timer.Timer();
      timer.start(method(:pollHeading), 250, true);
      headingTimer = timer;
    }
  }

  function onHide() as Void {
    View.onHide();
    var timer = headingTimer;
    if (timer != null) {
      timer.stop();
      headingTimer = null;
    }
  }

  function pollHeading() as Void {
    var currentHeading = Activity.getActivityInfo().currentHeading;
    if (currentHeading == null) {
      return;
    }

    var heading = AngleUtils.normalizeAngle(Math.toDegrees(currentHeading));
    if (!hasHeading || (heading - compassHeading).abs() >= 0.5f) {
      compassHeading = heading;
      hasHeading = true;
      WatchUi.requestUpdate();
    }
  }
}
