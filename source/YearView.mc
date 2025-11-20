import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Lang;
import Toybox.Math;

class YearView extends WatchUi.View {

  var model as Model?;
  var bitmaps as Bitmaps;

  function initialize(model as Model?) {
    View.initialize();

    self.model = model;
    bitmaps = new Bitmaps();
  }

  // Load your resources here
  function onLayout(dc as Dc) as Void {
    // setLayout(Rez.Layouts.MainLayout(dc));
  }

  // Called when this View is brought to the foreground. Restore
  // the state of this View and prepare it to be shown. This includes
  // loading resources into memory.
  function onShow() as Void {
  }

  // Update the view
  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    if (model == null) {
      return;
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    drawYearCircle(dc);
    drawDate(dc);
    drawDayLengthText(dc);
    drawDayLengthBar(dc);
  }

  function drawDate(dc as Dc) {
    var subscreen = WatchUi.getSubscreen();
    var x = subscreen.x + subscreen.width / 2;
    dc.drawText(x, 4, Graphics.FONT_MEDIUM, model.currentDate, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(x, 26, Graphics.FONT_MEDIUM, model.currentMonth, Graphics.TEXT_JUSTIFY_CENTER);
  }

  function drawDayLengthText(dc as Dc) {
    var x = 64;
    var y = 2;
    dc.drawText(x, y, Graphics.FONT_MEDIUM, model.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(x - 6, y + 22, Graphics.FONT_SMALL, model.dayLengthChange, Graphics.TEXT_JUSTIFY_CENTER);
  }

  function drawDayLengthBar(dc as Dc) {
    var x = 140;
    var y = 80;
    var width = 20;
    var height = 70;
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

  function drawYearCircle(dc as Dc) {
    var x = 67;
    var y = 110;
    var radius = 60;
    drawDayLengthChart(dc, x, y, radius);
    drawMonthIndicators(dc, x, y, radius);
    var angle = getAngleForDay(model.currentDayOfYear);
    drawNeedleGauge(dc, x, y, radius, angle);
  }

  function drawDayLengthChart(dc as Dc, x as Number, y as Number, radius as Number) {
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
      var angle = Math.toRadians(getAngleForDay(dayValue));
      var pointX = x - pointRadius * Math.sin(angle);
      var pointY = y - pointRadius * Math.cos(angle);
      polygonPoints.add([Math.round(pointX), Math.round(pointY)]);
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.fillPolygon(polygonPoints);
    dc.drawBitmap(x - radius, y - radius, bitmaps.dither.getBitmap());
  }

  function drawNeedleGauge(dc as Dc, x as Number, y as Number, radius as Number, angle as Numeric) {
    var rOpposite = radius * 0.6;

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(2);
    dc.drawCircle(x, y, radius);
    
    var angleRad = Math.toRadians(angle);

    // cos and sin are swapped and negated, fixes 90 degree rotation + inverted y axis
    var needleX = x - radius * Math.sin(angleRad);
    var needleY = y - radius * Math.cos(angleRad);

    // Thicker end is opposite
    var endRad = angleRad + Math.PI; // 180 degrees opposite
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

  function drawMonthIndicators(dc as Dc, x as Number, y as Number, radius as Number) {
    var innerRadius = radius - 4;
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(2);
    for (var idx = 0; idx < model.monthStartDays.size(); idx++) {
      var angle = getAngleForDay(model.monthStartDays[idx]);
      var angleRad = Math.toRadians(angle);

      var outerX = x - radius * Math.sin(angleRad);
      var outerY = y - radius * Math.cos(angleRad);
      var innerX = x - innerRadius * Math.sin(angleRad);
      var innerY = y - innerRadius * Math.cos(angleRad);

      dc.drawLine(Math.round(innerX), Math.round(innerY), Math.round(outerX), Math.round(outerY));
    }
  }

  function getAngleForDay(dayOfYear as Number) as Float {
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


  // Called when this View is removed from the screen. Save the
  // state of this View here. This includes freeing resources from
  // memory.
  function onHide() as Void {
  }
}
