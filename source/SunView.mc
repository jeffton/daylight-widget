import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Sensor;
import Toybox.Position;
import Toybox.Time;

class SunView extends WatchUi.View {

  var model as Model?;
  var compassHeading as Float = 0.0f;
  var hasHeading as Boolean = false;
  var sensorEventsEnabled as Boolean = false;
  var liveSunAzimuth as Float?;
  var lastSunUpdate as Number = 0;
  var bitmaps as Bitmaps;

  function initialize(model as Model?) {
    View.initialize();
    self.model = model;
    bitmaps = new Bitmaps();
  }

  function onShow() as Void {
    View.onShow();
    startCompassUpdates();
  }

  function onHide() as Void {
    View.onHide();
    stopCompassUpdates();
  }

  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    var compassX = 67;
    var compassY = 110;
    var compassRadius = 60;

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    drawCompassFace(dc, compassX, compassY, compassRadius);

    if (model == null) {
      drawNoDataMessage(dc, compassX, compassY);
      return;
    }

    drawDayLengthText(dc);
    drawDayLengthBar(dc);
    drawSunTrack(dc, compassX, compassY, compassRadius - 6);
    drawSunAngle(dc, compassX, compassY);
    drawYearCircle(dc);
  }

  private function drawCompassFace(dc as Dc, centerX as Number, centerY as Number, radius as Number) as Void {
    dc.setPenWidth(2);
    dc.drawCircle(centerX, centerY, radius);

    var tickStep = 30;
    for (var angle = 0; angle < 360; angle += tickStep) {
      var displayAngle = relativeAngle(angle);
      var longTick = (angle % 90 == 0);
      var outerPoint = getPointAtAngle(centerX, centerY, radius, displayAngle);
      var innerRadius = longTick ? radius - 14 : radius - 8;
      var innerPoint = getPointAtAngle(centerX, centerY, innerRadius, displayAngle);
      dc.setPenWidth(longTick ? 2 : 1);
      dc.drawLine(innerPoint[0], innerPoint[1], outerPoint[0], outerPoint[1]);

      if (longTick) {
        var labelPoint = getPointAtAngle(centerX, centerY, radius - 26, displayAngle);
        var label = getCardinalLabel(angle);
        dc.drawText(labelPoint[0], labelPoint[1] - 6, Graphics.FONT_TINY, label, Graphics.TEXT_JUSTIFY_CENTER);
      }
    }

    dc.setPenWidth(1);
    var northIndicatorStart = getPointAtAngle(centerX, centerY, radius - 24, 0);
    dc.drawLine(centerX, centerY - radius - 4, northIndicatorStart[0], northIndicatorStart[1]);
  }

  private function drawSunTrack(dc as Dc, centerX as Number, centerY as Number, radius as Number) as Void {
    var isClockwise = (model.azimuthDirection == "clockwise");
    ensureLiveSunAzimuth();
    var activeAzimuth = model.currentSunAzimuth;
    if (liveSunAzimuth != null) {
      activeAzimuth = liveSunAzimuth;
    }
    var minAngle = relativeAngle(model.minSunAzimuth);
    var maxAngle = relativeAngle(model.maxSunAzimuth);
    var currentAngle = relativeAngle(activeAzimuth);
    var sweep = computeSweep(minAngle, maxAngle, isClockwise);

    if (sweep > 0) {
      dc.setPenWidth(2);
      drawArcSegment(dc, centerX, centerY, radius, minAngle, sweep, isClockwise);
    }

    drawAngleMarker(dc, centerX, centerY, radius, minAngle);
    drawAngleMarker(dc, centerX, centerY, radius, maxAngle);

    drawCurrentLine(dc, centerX, centerY, radius, currentAngle);
  }

  private function drawSunAngle(dc as Dc, centerX as Number, centerY as Number) as Void {
    var angle = Math.round(model.currentSolarAltitude).toNumber();
    var angleText = angle.toString() + " deg";
    dc.drawText(centerX, centerY - 8, Graphics.FONT_MEDIUM, angleText, Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawNoDataMessage(dc as Dc, centerX as Number, centerY as Number) as Void {
    dc.drawText(centerX, centerY, Graphics.FONT_SMALL, "Need GPS for sun data", Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawCurrentLine(dc as Dc, centerX as Number, centerY as Number, radius as Number, angle as Float or Number) as Void {
    dc.setPenWidth(3);
    var tipPoint = getPointAtAngle(centerX, centerY, radius, angle);
    dc.drawLine(centerX, centerY, tipPoint[0], tipPoint[1]);
    dc.fillCircle(centerX, centerY, 4);
  }

  private function drawAngleMarker(dc as Dc, centerX as Number, centerY as Number, radius as Number, angle as Float or Number) as Void {
    var markerPoint = getPointAtAngle(centerX, centerY, radius, angle);
    dc.fillCircle(markerPoint[0], markerPoint[1], 3);
  }

  private function drawArcSegment(dc as Dc, centerX as Number, centerY as Number, radius as Number, startAngle as Float or Number, sweep as Float or Number, clockwise as Boolean) as Void {
    var step = 4;
    var traveled = 0.0;
    var currentAngle = startAngle;
    while (traveled < sweep) {
      var remaining = sweep - traveled;
      var nextStep = (step < remaining) ? step : remaining;
      var nextAngle = clockwise ? currentAngle - nextStep : currentAngle + nextStep;
      var startPoint = getPointAtAngle(centerX, centerY, radius, currentAngle);
      var nextPoint = getPointAtAngle(centerX, centerY, radius, nextAngle);
      dc.drawLine(startPoint[0], startPoint[1], nextPoint[0], nextPoint[1]);
      traveled += nextStep;
      currentAngle = nextAngle;
    }
  }

  private function relativeAngle(angle as Float or Number) as Float {
    return normalizeAngle(angle - compassHeading);
  }

  private function normalizeAngle(angle as Float or Number) as Float {
    var normalized = angle - 360.0 * Math.floor(angle / 360.0);
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized.toFloat();
  }

  private function computeSweep(startAngle as Float or Number, endAngle as Float or Number, clockwise as Boolean) as Float {
    if (clockwise) {
      var diff = startAngle - endAngle;
      if (diff < 0) {
        diff += 360;
      }
      return diff.toFloat();
    }

    var ccwDiff = endAngle - startAngle;
    if (ccwDiff < 0) {
      ccwDiff += 360;
    }
    return ccwDiff.toFloat();
  }

  private function getPointAtAngle(centerX as Number, centerY as Number, radius as Number, angle as Float or Number) as Array<Number> {
    var radians = Math.toRadians(angle);
    var x = centerX + radius * Math.sin(radians);
    var y = centerY - radius * Math.cos(radians);
    return [Math.round(x).toNumber(), Math.round(y).toNumber()];
  }

  private function getCardinalLabel(angle as Number) as String {
    if (angle == 0) {
      return "N";
    } else if (angle == 90) {
      return "E";
    } else if (angle == 180) {
      return "S";
    }
    return "W";
  }

  private function ensureLiveSunAzimuth() as Void {
    var now = Time.now();
    var nowSeconds = now.value();
    if (liveSunAzimuth != null && nowSeconds - lastSunUpdate < 60) {
      return;
    }

    var positionInfo = Position.getInfo();
    if (positionInfo.position == null) {
      return;
    }
    var latLon = positionInfo.position.toDegrees();
    var latitude = latLon[0].toFloat();
    var longitude = latLon[1].toFloat();
    var solarPosition = ModelFactory.calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition["declination"].toFloat();
    var hourAngle = solarPosition["hourAngle"].toFloat();
    liveSunAzimuth = ModelFactory.calculateSunAzimuth(latitude, declination, hourAngle).toFloat();
    lastSunUpdate = nowSeconds;
  }

  private function startCompassUpdates() as Void {
    if (sensorEventsEnabled) {
      return;
    }
    Sensor.enableSensorEvents(method(:onSensorInfo));
    sensorEventsEnabled = true;
  }

  private function stopCompassUpdates() as Void {
    if (!sensorEventsEnabled) {
      return;
    }
    Sensor.enableSensorEvents(null);
    sensorEventsEnabled = false;
  }

  function onSensorInfo(info as Sensor.Info) as Void {
    if (info.heading != null) {
      var headingDegrees = Math.toDegrees(info.heading);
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
  }

  private function drawDayLengthText(dc as Dc) {
    var x = 64;
    var y = 2;
    dc.drawText(x, y, Graphics.FONT_MEDIUM, model.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(x - 6, y + 22, Graphics.FONT_SMALL, model.dayLengthChange, Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawDayLengthBar(dc as Dc) {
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

  private function drawYearCircle(dc as Dc) {
    var subscreen = WatchUi.getSubscreen();
    if (subscreen == null) {
      return;
    }
    var centerX = subscreen.x + subscreen.width / 2;
    var centerY = subscreen.y + subscreen.height / 2;
    var size = (subscreen.width < subscreen.height) ? subscreen.width : subscreen.height;
    var radius = Math.floor(size / 2 - 4).toNumber();
    drawDate(dc, subscreen);
    drawDayLengthChart(dc, centerX, centerY, radius);
    drawMonthIndicators(dc, centerX, centerY, radius);
    var angle = getAngleForDay(model.currentDayOfYear);
    drawNeedleGauge(dc, centerX, centerY, radius, angle);
  }

  private function drawDate(dc as Dc, subscreen as Graphics.BoundingBox) {
    var centerX = subscreen.x + subscreen.width / 2;
    var topY = subscreen.y + 4;
    dc.drawText(centerX, topY, Graphics.FONT_MEDIUM, model.currentDate, Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(centerX, topY + 22, Graphics.FONT_MEDIUM, model.currentMonth, Graphics.TEXT_JUSTIFY_CENTER);
  }

  private function drawDayLengthChart(dc as Dc, x as Number, y as Number, radius as Number) {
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

  private function drawNeedleGauge(dc as Dc, x as Number, y as Number, radius as Number, angle as Numeric) {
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

  private function drawMonthIndicators(dc as Dc, x as Number, y as Number, radius as Number) {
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

  private function getAngleForDay(dayOfYear as Number) as Float {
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
