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

  function initialize(model as Model?) {
    View.initialize();
    self.model = model;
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

    var width = dc.getWidth();
    var height = dc.getHeight();
    var centerX = width / 2;
    var centerY = height / 2;
    var shorterSide = (width < height) ? width : height;
    var radius = Math.floor(shorterSide / 2 - 16).toNumber();

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    drawCompassFace(dc, centerX, centerY, radius);

    if (model == null) {
      drawNoDataMessage(dc, centerX, centerY);
      return;
    }

    drawSunTrack(dc, centerX, centerY, radius - 6);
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
    if (positionInfo == null || positionInfo.position == null) {
      return;
    }
    var latLon = positionInfo.position.toDegrees();
    if (latLon == null || latLon.size() < 2) {
      return;
    }

    var latitude = latLon[0].toFloat();
    var longitude = latLon[1].toFloat();
    var solarPosition = ModelFactory.calculateSolarPosition(now, latitude, longitude, positionInfo.position);
    var declination = solarPosition["declination"].toFloat();
    var hourAngle = solarPosition["hourAngle"].toFloat();
    liveSunAzimuth = ModelFactory.calculateSunAzimuth(latitude, declination, hourAngle).toFloat();
    lastSunUpdate = nowSeconds;
  }

  private function startCompassUpdates() as Void {
    if (sensorEventsEnabled || !(Sensor has :enableSensorEvents)) {
      return;
    }
    Sensor.enableSensorEvents(method(:onSensorInfo));
    sensorEventsEnabled = true;
  }

  private function stopCompassUpdates() as Void {
    if (!sensorEventsEnabled || !(Sensor has :enableSensorEvents)) {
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
}
