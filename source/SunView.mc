import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Math;

class SunView extends WatchUi.View {

  var model as Model?;
  var gaugeRadius as Number = 60;
  var altitudeBarHeight as Number = 110;

  function initialize(model as Model?) {
    View.initialize();

    self.model = model;
  }

  // Called when this View is brought to the foreground. Restore
  // the state of this View and prepare it to be shown. This includes
  // loading resources into memory.
  function onShow() as Void {
  }

  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    if (model == null) {
      return;
    }

    var width = dc.getWidth();
    var height = dc.getHeight();
    var gaugeCenterX = gaugeRadius + 18;
    var gaugeCenterY = height - gaugeRadius - 12;
    var barWidth = 26;
    var barX = width - barWidth - 14;
    var barY = height - altitudeBarHeight - 16;

    drawTopText(dc, gaugeCenterX);
    drawAzimuthGauge(dc, gaugeCenterX, gaugeCenterY);
    drawAltitudeBar(dc, barX, barY, barWidth);
  }

  function drawTopText(dc as Dc, centerX as Number) as Void {
    var topY = 6;
    var azText = "Az " + formatAngle(model.currentSunAzimuth);
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(centerX, topY, Graphics.FONT_MEDIUM, azText, Graphics.TEXT_JUSTIFY_CENTER);

    var direction = (model.azimuthDirection == "counterclockwise") ? "CCW" : "CW";
    var rangeText = formatAngle(model.minSunAzimuth) + " - " + formatAngle(model.maxSunAzimuth) + " " + direction;
    dc.drawText(centerX, topY + 22, Graphics.FONT_SMALL, rangeText, Graphics.TEXT_JUSTIFY_CENTER);
  }

  function drawAzimuthGauge(dc as Dc, centerX as Number, centerY as Number) as Void {
    var radius = gaugeRadius;

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(2);
    dc.drawCircle(centerX, centerY, radius);

    var cardinalAngles = [0, 90, 180, 270];
    var cardinalLabels = ["N", "E", "S", "W"];
    for (var idx = 0; idx < cardinalAngles.size(); idx++) {
      drawCardinalTick(
        dc,
        centerX,
        centerY,
        radius,
        cardinalAngles[idx],
        cardinalLabels[idx]
      );
    }

    drawAzimuthMarker(dc, centerX, centerY, radius, model.minSunAzimuth);
    drawAzimuthMarker(dc, centerX, centerY, radius, model.maxSunAzimuth);
    drawAzimuthNeedle(dc, centerX, centerY, radius, model.currentSunAzimuth);
  }

  function drawCardinalTick(dc as Dc, centerX as Number, centerY as Number, radius as Number, angle as Number, label as String) as Void {
    var rad = Math.toRadians(angle);
    var outerX = centerX - radius * Math.sin(rad);
    var outerY = centerY - radius * Math.cos(rad);
    var innerX = centerX - (radius - 6) * Math.sin(rad);
    var innerY = centerY - (radius - 6) * Math.cos(rad);
    dc.drawLine(Math.round(innerX), Math.round(innerY), Math.round(outerX), Math.round(outerY));

    var labelRadius = radius + 8;
    var labelX = centerX - labelRadius * Math.sin(rad);
    var labelY = centerY - labelRadius * Math.cos(rad);
    dc.drawText(Math.round(labelX), Math.round(labelY) - 4, Graphics.FONT_TINY, label, Graphics.TEXT_JUSTIFY_CENTER);
  }

  function drawAzimuthMarker(dc as Dc, centerX as Number, centerY as Number, radius as Number, angle as Number) as Void {
    var rad = Math.toRadians(angle);
    var markerRadius = radius + 2;
    var markerX = centerX - markerRadius * Math.sin(rad);
    var markerY = centerY - markerRadius * Math.cos(rad);
    dc.fillCircle(Math.round(markerX), Math.round(markerY), 3);
  }

  function drawAzimuthNeedle(dc as Dc, centerX as Number, centerY as Number, radius as Number, angle as Number) as Void {
    var angleRad = Math.toRadians(angle);
    var tipX = centerX - radius * Math.sin(angleRad);
    var tipY = centerY - radius * Math.cos(angleRad);
    var tailX = centerX + 12 * Math.sin(angleRad);
    var tailY = centerY + 12 * Math.cos(angleRad);

    dc.drawLine(Math.round(tailX), Math.round(tailY), Math.round(tipX), Math.round(tipY));
    dc.fillCircle(centerX, centerY, 4);
  }

  function drawAltitudeBar(dc as Dc, x as Number, y as Number, barWidth as Number) as Void {

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawRectangle(x, y, barWidth, altitudeBarHeight);

    var maxAltitude = model.maxSolarAltitude;
    var currentAltitude = model.currentSolarAltitude;
    var ratio = 0.0;
    if (maxAltitude > 0) {
      ratio = currentAltitude / maxAltitude;
    }
    if (ratio < 0) {
      ratio = 0;
    } else if (ratio > 1) {
      ratio = 1;
    }

    var fillHeight = Math.round(altitudeBarHeight * ratio).toNumber();
    if (fillHeight > 0) {
      var fillY = y + altitudeBarHeight - fillHeight;
      dc.fillRectangle(x + 3, fillY, barWidth - 6, fillHeight);
    }

    var centerX = x + barWidth / 2;
    dc.drawText(centerX, y - 18, Graphics.FONT_SMALL, "Alt " + formatAngle(currentAltitude), Graphics.TEXT_JUSTIFY_CENTER);
    dc.drawText(centerX, y + altitudeBarHeight + 4, Graphics.FONT_TINY, "Max " + formatAngle(maxAltitude), Graphics.TEXT_JUSTIFY_CENTER);
  }

  function formatAngle(value as Number) as String {
    var rounded = Math.round(value).toNumber();
    return rounded.toString() + " deg";
  }
}
