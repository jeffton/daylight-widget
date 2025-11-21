import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

class YearCircleRenderer {

  var bitmaps as Bitmaps;

  function initialize(bitmaps as Bitmaps) {
    self.bitmaps = bitmaps;
  }

  function draw(dc as Dc, model as Model) as Void {
    var subscreen = WatchUi.getSubscreen();
    var centerX = subscreen.x + subscreen.width / 2;
    var centerY = subscreen.y + subscreen.height / 2;
    var size = (subscreen.width < subscreen.height) ? subscreen.width : subscreen.height;
    var radius = Math.floor(size / 2).toNumber();
    drawDayLengthChart(dc, model, centerX, centerY, radius);
    drawMonthIndicators(dc, model, centerX, centerY, radius);
    var angle = getAngleForDay(model, model.currentDayOfYear);
    drawNeedleGauge(dc, centerX, centerY, radius, angle);
  }

  private function drawDayLengthChart(dc as Dc, model as Model, x as Number, y as Number, radius as Number) {
    var samples = model.dayLengthSamples;
    var maxMinutes = durationMinutes(model.longestDayDuration);
    if (samples.size() == 0 || maxMinutes <= 0) {
      return;
    }

    var polygonPoints = [];
    for (var idx = 0; idx < samples.size(); idx++) {
      var sample = samples[idx];
      var dayValue = sample["day"];
      var duration = sample["duration"] as Time.Duration;
      var minuteValue = durationMinutes(duration);
      var ratio = minuteValue.toFloat() / maxMinutes.toFloat();
      if (ratio < 0) {
        ratio = 0;
      } else if (ratio > 1) {
        ratio = 1;
      }

      var pointRadius = radius * ratio;
      var angle = Math.toRadians(getAngleForDay(model, dayValue));
      var pointX = x - pointRadius * Math.sin(angle);
      var pointY = y - pointRadius * Math.cos(angle);
      polygonPoints.add([Math.round(pointX), Math.round(pointY)]);
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.fillPolygon(polygonPoints);
    dc.drawBitmap(x - radius, y - radius, bitmaps.dither.getBitmap());
  }

  private function drawNeedleGauge(dc as Dc, x as Number, y as Number, radius as Number, angle as Numeric) {
    var rOpposite = radius * 0.6;

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(2);
    var angleRad = Math.toRadians(angle);

    var needleX = x - radius * Math.sin(angleRad);
    var needleY = y - radius * Math.cos(angleRad);

    var endRad = angleRad + Math.PI;
    var p1Rad = endRad - Math.PI / 24;
    var p2Rad = endRad + Math.PI / 24;

    var p1X = x - rOpposite * Math.sin(p1Rad);
    var p1Y = y - rOpposite * Math.cos(p1Rad);
    var p2X = x - rOpposite * Math.sin(p2Rad);
    var p2Y = y - rOpposite * Math.cos(p2Rad);

    dc.fillPolygon([
        [Math.round(needleX), Math.round(needleY)],
        [Math.round(p1X), Math.round(p1Y)],
        [Math.round(p2X), Math.round(p2Y)]
    ]);

    dc.fillCircle(x, y, radius / 12);
  }

  private function drawMonthIndicators(dc as Dc, model as Model, x as Number, y as Number, radius as Number) {
    var innerRadius = radius - 4;
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(2);
    for (var idx = 0; idx < model.monthStartDays.size(); idx++) {
      var angle = getAngleForDay(model, model.monthStartDays[idx]);
      var angleRad = Math.toRadians(angle);

      var outerX = x - radius * Math.sin(angleRad);
      var outerY = y - radius * Math.cos(angleRad);
      var innerX = x - innerRadius * Math.sin(angleRad);
      var innerY = y - innerRadius * Math.cos(angleRad);

      dc.drawLine(Math.round(innerX), Math.round(innerY), Math.round(outerX), Math.round(outerY));
    }
  }

  private function getAngleForDay(model as Model, dayOfYear as Number) as Float {
    var daysInYear = model.daysInYear;
    var dayDiff = dayOfYear - model.longestDayOfYear;
    while (dayDiff < 0) {
      dayDiff += daysInYear;
    }
    var dayFraction = dayDiff.toFloat() / daysInYear;
    var angle = 360.0 - (dayFraction * 360.0);
    if (angle == 360.0) {
      angle = 0.0;
    }
    return angle;
  }

  private function durationMinutes(duration as Time.Duration) as Float {
    return duration.value().toFloat() / 60.0;
  }
}
