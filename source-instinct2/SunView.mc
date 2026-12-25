import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class SunView extends SolarHeadingView {

  var compassModel as CompassModel?;
  var yearModel as YearModel?;
  var bitmaps as Bitmaps;
  var compassRenderer as CompassRenderer;
  var yearCircleRenderer as YearCircleRenderer;

  function initialize(compassModel as CompassModel?, yearModel as YearModel?) {
    SolarHeadingView.initialize();
    self.compassModel = compassModel;
    self.yearModel = yearModel;
    bitmaps = new Bitmaps();
    compassRenderer = new CompassRenderer(bitmaps.ditherLarge.getBitmap(), false);
    yearCircleRenderer = new YearCircleRenderer(bitmaps);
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
    compassRenderer.draw(dc, compassModel, compassHeading, compassX, compassY, compassRadius, 8);

    drawSunriseSunsetText(dc);
    drawDayLengthBar(dc);
    yearCircleRenderer.draw(dc, yearModel);
  }

  private function drawNoDataMessage(dc as Dc) as Void {
    var centerX = dc.getWidth() / 2;
    var centerY = dc.getHeight() / 2;
    dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM, "Ingen position", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
  }

  private function drawSunriseSunsetText(dc as Dc) {
    var x = 92;
    var y = 0;
    dc.drawText(x, y, Graphics.FONT_SMALL, compassModel.sunriseDisplay, Graphics.TEXT_JUSTIFY_RIGHT);
    dc.drawText(x, y + 20, Graphics.FONT_SMALL, compassModel.sunsetDisplay, Graphics.TEXT_JUSTIFY_RIGHT);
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
