import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Activity;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

class SunView extends WatchUi.View {

  var model as Model?;
  var compassHeading as Float = 0.0f;
  var hasHeading as Boolean = false;
  var headingTimer as Timer.Timer?;
  var bitmaps as Bitmaps;
  var compassRenderer as CompassRenderer;
  var yearCircleRenderer as YearCircleRenderer;

  function initialize(model as Model?) {
    View.initialize();
    self.model = model;
    bitmaps = new Bitmaps();
    compassRenderer = new CompassRenderer(bitmaps);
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

    if (model == null) {
      drawNoDataMessage(dc);
      return;
    }

    var compassX = 67;
    var compassY = 110;
    var compassRadius = 60;
    compassRenderer.draw(dc, model, compassHeading, compassX, compassY, compassRadius);

    drawDayLengthText(dc);
    drawDayLengthBar(dc);
    yearCircleRenderer.draw(dc, model);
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
    dc.drawText(x, y, Graphics.FONT_MEDIUM, model.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(x - 6, y + 22, Graphics.FONT_SMALL, model.dayLengthChange, Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawDayLengthBar(dc as Dc) {
    var x = 142;
    var y = 80;
    var width = 15;
    var height = 70;
    dc.setPenWidth(2);
    dc.drawRectangle(x, y, width, height);
    var currentMinutes = durationMinutes(model.currentDayDuration);
    var minMinutes = durationMinutes(model.shortestDayDuration);
    var maxMinutes = durationMinutes(model.longestDayDuration);
    var spanMinutes = maxMinutes - minMinutes;
    if (spanMinutes <= 0) {
      return;
    }

    var dayLengthAsHeight = Math.round(
      (currentMinutes - minMinutes).toFloat() * height /
      spanMinutes.toFloat()
    );

    dc.fillRectangle(x, y + height - dayLengthAsHeight, width, dayLengthAsHeight);
  }

  private function durationMinutes(duration as Time.Duration) as Float {
    return duration.value().toFloat() / 60.0;
  }
}
