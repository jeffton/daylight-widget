import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Activity;
import Toybox.Timer;
import Toybox.WatchUi;

class SunView extends WatchUi.View {

  var compassModel as CompassModel?;
  var yearModel as YearModel?;
  var compassHeading as Float = 0.0f;
  var hasHeading as Boolean = false;
  var headingTimer as Timer.Timer?;
  var bitmaps as Bitmaps;
  var compassRenderer as CompassRenderer;
  var yearCircleRenderer as YearCircleRenderer;

  function initialize(compassModel as CompassModel?, yearModel as YearModel?) {
    View.initialize();
    self.compassModel = compassModel;
    self.yearModel = yearModel;
    bitmaps = new Bitmaps();
    compassRenderer = new CompassRenderer(bitmaps.ditherLarge.getBitmap());
    yearCircleRenderer = new YearCircleRenderer(bitmaps);
  }

  function onShow() as Void {
    View.onShow();
    startHeadingUpdates();
  }

  function onHide() as Void {
    View.onHide();
    stopHeadingUpdates();
  }

  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    if (compassModel == null || yearModel == null) {
      drawNoDataMessage(dc);
      return;
    }

    var compassX = 67;
    var compassY = 110;
    var compassRadius = 60;
    compassRenderer.draw(dc, compassModel, compassHeading, compassX, compassY, compassRadius, true, true, 8);

    drawDayLengthText(dc);
    drawDayLengthBar(dc);
    yearCircleRenderer.draw(dc, yearModel);
  }

  private function drawNoDataMessage(dc as Dc) as Void {
    var centerX = dc.getWidth() / 2;
    var centerY = dc.getHeight() / 2;
    dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM, "Ingen position", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
  }

  private function normalizeAngle(angle as Float or Number) as Float {
    var normalized = angle - 360.0 * Math.floor(angle / 360.0);
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized.toFloat();
  }

  private function startHeadingUpdates() as Void {
    if (headingTimer != null) {
      return;
    }
    headingTimer = new Timer.Timer();
    headingTimer.start(method(:pollHeading), 250, true);
  }

  private function stopHeadingUpdates() as Void {
    if (headingTimer == null) {
      return;
    }
    headingTimer.stop();
    headingTimer = null;
  }

  function pollHeading() as Void {
    var info = Activity.getActivityInfo();
    if (info == null) {
      return;
    }
    var currentHeading = info.currentHeading;
    if (currentHeading == null) {
      return;
    }
    var headingDegrees = Math.toDegrees(currentHeading);
    headingDegrees = normalizeAngle(headingDegrees);
    var delta = headingDegrees - compassHeading;
    if (delta < 0) {
      delta = -delta;
    }
    if (!hasHeading || delta >= 0.5) {
      compassHeading = headingDegrees.toFloat();
      hasHeading = true;
      WatchUi.requestUpdate();
    }
  }

  private function drawDayLengthText(dc as Dc) {
    var x = 64;
    var y = 2;
    dc.drawText(x, y, Graphics.FONT_MEDIUM, compassModel.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(x - 6, y + 22, Graphics.FONT_SMALL, compassModel.dayLengthChange, Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawDayLengthBar(dc as Dc) {
    var x = 142;
    var y = 80;
    var width = 15;
    var height = 70;
    dc.setPenWidth(2);
    dc.drawRectangle(x, y, width, height);
    var currentDuration = compassModel.currentDayDuration.value();
    var minDuration = yearModel.shortestDayDuration.value();
    var maxDuration = yearModel.longestDayDuration.value();
    var spanDuration = maxDuration - minDuration;
    if (spanDuration <= 0) {
      return;
    }

    var dayLengthAsHeight = Math.round(
      (currentDuration - minDuration).toFloat() * height /
      spanDuration.toFloat()
    );

    dc.fillRectangle(x, y + height - dayLengthAsHeight, width, dayLengthAsHeight);
  }
}
