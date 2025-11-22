import Toybox.Graphics;
import Toybox.Math;
import Toybox.Position;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Lang;

(:glance)
class CompassRenderer {

  var overlayBitmap as BitmapResource;
  var liveSunAzimuth as Float?;
  var lastSunUpdate as Number = 0;
  var compassHeading as Float = 0.0f;
  var updateLiveSun as Boolean = true;
  var isGlance as Boolean = false;

  function initialize(overlayBitmap as BitmapResource, isGlance as Boolean) {
    self.overlayBitmap = overlayBitmap;
    self.isGlance = isGlance;
    updateLiveSun = !isGlance;
  }

  function draw(dc as Dc, model as CompassModel, heading as Float, centerX as Number, centerY as Number, radius as Number, sunRadius as Number) as Void {
    compassHeading = heading;
    drawSunTrack(dc, model, centerX, centerY, radius - 6, sunRadius, updateLiveSun);
    drawCompassFace(dc, centerX, centerY, radius);
    if (!isGlance) {
      drawSunAngle(dc, model, centerX, centerY);
    }
  }

  private function drawCompassFace(dc as Dc, centerX as Number, centerY as Number, radius as Number) as Void {
    dc.setPenWidth(2);
    dc.drawCircle(centerX, centerY, radius);
    drawNorthIndicator(dc, centerX, centerY, radius);

    if (isGlance) {
      return;
    }

    var tickStep = 90;
    for (var angle = 0; angle < 360; angle += tickStep) {
      var displayAngle = relativeAngle(angle);
      var outerPoint = getPointAtAngle(centerX, centerY, radius, displayAngle);
      var innerRadius = radius - 14;
      var innerPoint = getPointAtAngle(centerX, centerY, innerRadius, displayAngle);
      if (angle != 0) {
        dc.setPenWidth(2);
        dc.drawLine(innerPoint[0], innerPoint[1], outerPoint[0], outerPoint[1]);
      }

      var labelPoint = getPointAtAngle(centerX, centerY, radius - 26, displayAngle);
      var label = getCardinalLabel(angle);
      dc.drawText(labelPoint[0], labelPoint[1], Graphics.FONT_TINY, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
  }

  private function drawSunTrack(dc as Dc, model as CompassModel, centerX as Number, centerY as Number, radius as Number, sunRadius as Number, updateLiveSun as Boolean) as Void {
    var isClockwise = (model.azimuthDirection == "clockwise");
    if (updateLiveSun) {
      ensureLiveSunAzimuth();
    }
    var activeAzimuth = model.currentSunAzimuth;
    if (liveSunAzimuth != null) {
      activeAzimuth = liveSunAzimuth;
    }
    var minAngle = relativeAngle(model.minSunAzimuth);
    var maxAngle = relativeAngle(model.maxSunAzimuth);
    var currentAngle = relativeAngle(activeAzimuth);
    var overlayRadius = radius + 6;

    if (minAngle != maxAngle) {
      dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
      dc.setPenWidth(40);
      var startArcAngle = normalizeAngle(90 - minAngle);
      var endArcAngle = normalizeAngle(90 - maxAngle);
      var direction = isClockwise ? Graphics.ARC_COUNTER_CLOCKWISE : Graphics.ARC_CLOCKWISE;
      dc.drawArc(centerX, centerY, radius-15, direction, startArcAngle, endArcAngle);
      dc.drawBitmap(centerX - overlayRadius, centerY - overlayRadius, overlayBitmap);
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    var sunPoint = getPointAtAngle(centerX, centerY, radius, currentAngle);
    dc.fillCircle(sunPoint[0], sunPoint[1], sunRadius);
  }

  private function drawSunAngle(dc as Dc, model as CompassModel, centerX as Number, centerY as Number) as Void {
    var angle = Math.round(model.currentSolarAltitude).toNumber();
    var angleText = angle.toString() + "°";
    dc.drawText(centerX, centerY, Graphics.FONT_MEDIUM, angleText, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
  }

  private function drawNorthIndicator(dc as Dc, centerX as Number, centerY as Number, radius as Number) as Void {
    var angle = relativeAngle(0);
    var tipRadius = isGlance ? (radius - 6) : (radius - 12);
    var baseRadius = radius;
    var baseOffsetDeg = 10;
    var tip = getPointAtAngle(centerX, centerY, tipRadius, angle);
    var baseLeft = getPointAtAngle(centerX, centerY, baseRadius, angle + baseOffsetDeg);
    var baseRight = getPointAtAngle(centerX, centerY, baseRadius, angle - baseOffsetDeg);
    var polygon = [
      [tip[0], tip[1]],
      [baseLeft[0], baseLeft[1]],
      [baseRight[0], baseRight[1]]
    ];
    dc.fillPolygon(polygon);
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

  private function getPointAtAngle(centerX as Number, centerY as Number, radius as Number, angle as Float or Number) as Array<Numeric> {
    var radians = Math.toRadians(angle);
    var x = centerX + radius * Math.sin(radians);
    var y = centerY - radius * Math.cos(radians);
    return [Math.round(x), Math.round(y)];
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
    var solarPosition = SolarCalculator.calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition.declination;
    var hourAngle = solarPosition.hourAngle;
    liveSunAzimuth = SolarCalculator.calculateSunAzimuth(latitude, declination, hourAngle).toFloat();
    lastSunUpdate = nowSeconds;
  }
}
