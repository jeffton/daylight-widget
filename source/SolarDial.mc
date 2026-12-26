import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

(:glance)
class SolarDial {
  static function draw(dc as Dc, model as CompassModel, x as Number, y as Number, radius as Number, heading as Float, compact as Boolean) as Void {
    var trackRadius = radius - (compact ? 4 : 7);

    DaylightTheme.ink(dc, DaylightTheme.DIAL_BG);
    dc.fillCircle(x, y, radius);

    drawDaySweep(dc, model, x, y, radius, trackRadius, heading, compact);

    dc.setPenWidth(compact ? 1 : 2);
    DaylightTheme.ink(dc, DaylightTheme.DIAL_RIM);
    dc.drawCircle(x, y, radius);

    if (compact) {
      drawCompactRose(dc, x, y, radius);
    } else {
      drawFullRose(dc, x, y, radius, heading);
    }

    drawSunOrb(dc, model, x, y, trackRadius, heading, compact);

    if (!compact) {
      drawAltitude(dc, model, x, y);
    }
  }

  private static function drawDaySweep(
    dc as Dc,
    model as CompassModel,
    x as Number,
    y as Number,
    radius as Number,
    trackRadius as Number,
    heading as Float,
    compact as Boolean
  ) as Void {
    var startAngle = Math.round(AngleUtils.normalizeAngle(90.0f - model.minSunAzimuth + heading)).toNumber() % 360;
    var endAngle = Math.round(AngleUtils.normalizeAngle(90.0f - model.maxSunAzimuth + heading)).toNumber() % 360;
    var direction = model.isAzimuthClockwise ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE;

    dc.setPenWidth(compact ? 3 : 5);
    DaylightTheme.ink(dc, DaylightTheme.TRACK);
    dc.drawCircle(x, y, trackRadius);

    if (startAngle == endAngle) {
      if (model.currentDayDuration.value() >= 43200) {
        drawFullRingSweep(dc, x, y, radius, trackRadius, compact);
      }
      return;
    }

    if (compact) {
      DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_DEEP);
      dc.setPenWidth(14);
      dc.drawArc(x, y, radius - 14, direction, startAngle, endAngle);

      DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_MID);
      dc.setPenWidth(7);
      dc.drawArc(x, y, radius - 9, direction, startAngle, endAngle);

      DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
      dc.setPenWidth(4);
      dc.drawArc(x, y, trackRadius, direction, startAngle, endAngle);
      return;
    }

    DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_DEEP);
    dc.setPenWidth(28);
    dc.drawArc(x, y, radius - 26, direction, startAngle, endAngle);

    DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_MID);
    dc.setPenWidth(14);
    dc.drawArc(x, y, radius - 15, direction, startAngle, endAngle);

    DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
    dc.setPenWidth(6);
    dc.drawArc(x, y, trackRadius, direction, startAngle, endAngle);

    drawHorizonTick(dc, x, y, trackRadius, model.minSunAzimuth - heading, DaylightTheme.SUN_GOLD);
    drawHorizonTick(dc, x, y, trackRadius, model.maxSunAzimuth - heading, DaylightTheme.SUN_CORAL);
  }

  private static function drawFullRingSweep(dc as Dc, x as Number, y as Number, radius as Number, trackRadius as Number, compact as Boolean) as Void {
    DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_DEEP);
    dc.setPenWidth(compact ? 14 : 26);
    dc.drawCircle(x, y, compact ? radius - 14 : radius - 25);

    DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
    dc.setPenWidth(compact ? 4 : 6);
    dc.drawCircle(x, y, trackRadius);
  }

  private static function drawHorizonTick(dc as Dc, x as Number, y as Number, trackRadius as Number, bearing as Float, color as Number) as Void {
    var inner = DaylightTheme.point(x, y, trackRadius - 6, bearing);
    var outer = DaylightTheme.point(x, y, trackRadius + 4, bearing);
    DaylightTheme.ink(dc, color);
    dc.setPenWidth(2);
    dc.drawLine(inner[0], inner[1], outer[0], outer[1]);
  }

  private static function drawCompactRose(dc as Dc, x as Number, y as Number, radius as Number) as Void {
    drawNorthTriangle(dc, x, y, radius, 0.0f, true);

    dc.setPenWidth(1);
    DaylightTheme.ink(dc, DaylightTheme.TICK);
    for (var bearing = 90; bearing < 360; bearing += 90) {
      var inner = DaylightTheme.point(x, y, radius - 9, bearing);
      var outer = DaylightTheme.point(x, y, radius - 4, bearing);
      dc.drawLine(inner[0], inner[1], outer[0], outer[1]);
    }

    DaylightTheme.ink(dc, DaylightTheme.DIAL_RIM);
    dc.fillCircle(x, y, 2);
  }

  private static function drawFullRose(dc as Dc, x as Number, y as Number, radius as Number, heading as Float) as Void {
    for (var deg = 30; deg < 360; deg += 30) {
      var isCardinal = (deg % 90) == 0;
      var innerR = isCardinal ? radius - 13 : radius - 11;
      var outerR = radius - 7;
      var bearing = deg.toFloat() - heading;
      var inner = DaylightTheme.point(x, y, innerR, bearing);
      var outer = DaylightTheme.point(x, y, outerR, bearing);
      dc.setPenWidth(isCardinal ? 2 : 1);
      DaylightTheme.ink(dc, isCardinal ? DaylightTheme.MUTED : DaylightTheme.TICK);
      dc.drawLine(inner[0], inner[1], outer[0], outer[1]);
    }

    drawNorthTriangle(dc, x, y, radius, heading, false);

    var labels = ["N", "E", "S", "W"];
    for (var i = 0; i < labels.size(); i++) {
      var pt = DaylightTheme.point(x, y, radius - 29, i * 90.0f - heading);
      DaylightTheme.ink(dc, i == 0 ? DaylightTheme.WHITE : DaylightTheme.MUTED);
      dc.drawText(pt[0], pt[1], Graphics.FONT_XTINY, labels[i], DaylightTheme.CENTER);
    }
  }

  private static function drawNorthTriangle(dc as Dc, x as Number, y as Number, radius as Number, heading as Float, compact as Boolean) as Void {
    var bearing = -heading;
    var tipR = compact ? radius - 10 : radius - 15;
    var baseR = radius - 1;
    var spread = compact ? 9.0f : 6.5f;
    var tip = DaylightTheme.point(x, y, tipR, bearing);
    var left = DaylightTheme.point(x, y, baseR, bearing - spread);
    var right = DaylightTheme.point(x, y, baseR, bearing + spread);
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.fillPolygon([tip, left, right]);
  }

  private static function drawSunOrb(dc as Dc, model as CompassModel, x as Number, y as Number, trackRadius as Number, heading as Float, compact as Boolean) as Void {
    var sun = DaylightTheme.point(x, y, trackRadius, model.currentSunAzimuth - heading);
    var isDay = model.currentSolarAltitude >= -0.833f;
    var glowColor = isDay ? DaylightTheme.SUN_GLOW_MID : DaylightTheme.NIGHT_GLOW;
    var orbColor = isDay ? DaylightTheme.SUN_GOLD : DaylightTheme.NIGHT_BLUE;
    var coreColor = isDay ? DaylightTheme.SUN_CORE : DaylightTheme.NIGHT_CORE;

    var haloR = compact ? 7 : 10;
    var orbR = compact ? 5 : 7;
    var coreR = compact ? 2 : 3;

    DaylightTheme.ink(dc, glowColor);
    dc.fillCircle(sun[0], sun[1], haloR);
    DaylightTheme.ink(dc, orbColor);
    dc.fillCircle(sun[0], sun[1], orbR);
    DaylightTheme.ink(dc, coreColor);
    dc.fillCircle(sun[0], sun[1], coreR);
  }

  private static function drawAltitude(dc as Dc, model as CompassModel, x as Number, y as Number) as Void {
    var isDay = model.currentSolarAltitude >= -0.833f;
    var altitude = Math.round(model.currentSolarAltitude).toNumber().toString();
    DaylightTheme.ink(dc, isDay ? DaylightTheme.SUN_GOLD : DaylightTheme.NIGHT_BLUE);
    dc.drawText(x, y, Graphics.FONT_LARGE, altitude + "°", DaylightTheme.CENTER);
  }
}
