import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

(:glance)
class SolarDial {
  static function draw(dc as Dc, model as CompassModel, x as Number, y as Number, radius as Number, heading as Float, compact as Boolean) as Void {
    var cone = buildConePolygon(model, x, y, getTrackRadius(radius, compact), heading);
    drawWithCone(dc, model, x, y, radius, heading, compact, cone);
  }

  static function buildCompactCone(model as CompassModel, x as Number, y as Number, radius as Number) as Array<[Number, Number]> {
    return buildConePolygon(model, x, y, getTrackRadius(radius, true), 0.0f);
  }

  static function drawWithCone(
    dc as Dc, model as CompassModel, x as Number, y as Number, radius as Number,
    heading as Float, compact as Boolean, cone as Array<[Number, Number]>
  ) as Void {
    var trackRadius = getTrackRadius(radius, compact);

    DaylightTheme.ink(dc, DaylightTheme.DIAL_BG);
    dc.fillCircle(x, y, radius);

    drawDaySweep(dc, model, x, y, radius, trackRadius, heading, compact, cone);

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

  private static function getTrackRadius(radius as Number, compact as Boolean) as Number {
    return radius - (compact ? 4 : 7);
  }

  static function coneSweepDegrees(model as CompassModel) as Float {
    if (model.isAzimuthClockwise) {
      return AngleUtils.normalizeAngle(model.maxSunAzimuth - model.minSunAzimuth);
    }
    return AngleUtils.normalizeAngle(model.minSunAzimuth - model.maxSunAzimuth);
  }

  static function buildConePolygon(
    model as CompassModel,
    x as Number,
    y as Number,
    coneRadius as Number,
    heading as Float
  ) as Array<[Number, Number]> {
    var sweep = coneSweepDegrees(model);
    if (sweep <= 0.0f) {
      return [] as Array<[Number, Number]>;
    }

    var steps = Math.ceil(sweep / 6.0f).toNumber();
    if (steps < 1) {
      steps = 1;
    } else if (steps > 60) {
      steps = 60;
    }

    var startBearing = model.minSunAzimuth - heading;
    var stepDelta = (model.isAzimuthClockwise ? sweep : -sweep) / steps.toFloat();
    var points = [[x, y]] as Array<[Number, Number]>;
    for (var i = 0; i <= steps; i++) {
      points.add(DaylightTheme.point(x, y, coneRadius, startBearing + i * stepDelta));
    }
    return points;
  }

  static function arcAnglesForSweep(model as CompassModel, heading as Float, sweep as Float) as [Number, Number] {
    var startAngle = Math.round(AngleUtils.normalizeAngle(90.0f - model.minSunAzimuth + heading)).toNumber() % 360;
    var endAngle = Math.round(AngleUtils.normalizeAngle(90.0f - model.maxSunAzimuth + heading)).toNumber() % 360;
    if (startAngle == endAngle) {
      var nudge = (sweep < 180.0f)
        ? (model.isAzimuthClockwise ? 359 : 1)
        : (model.isAzimuthClockwise ? 1 : 359);
      endAngle = (startAngle + nudge) % 360;
    }
    return [startAngle, endAngle];
  }

  private static function drawDaySweep(
    dc as Dc,
    model as CompassModel,
    x as Number,
    y as Number,
    radius as Number,
    trackRadius as Number,
    heading as Float,
    compact as Boolean,
    cone as Array<[Number, Number]>
  ) as Void {
    var sweep = coneSweepDegrees(model);
    if (sweep <= 0.0f) {
      if (model.currentDayDuration.value() >= 43200) {
        drawFullRingSweep(dc, x, y, radius, trackRadius, compact);
      } else {
        drawTrackRing(dc, x, y, trackRadius, compact);
      }
      return;
    }

    DaylightTheme.ink(dc, DaylightTheme.SUN_CONE);
    dc.fillPolygon(cone);

    drawTrackRing(dc, x, y, trackRadius, compact);

    var arcAngles = arcAnglesForSweep(model, heading, sweep);
    var startAngle = arcAngles[0];
    var endAngle = arcAngles[1];
    var direction = model.isAzimuthClockwise ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE;

    if (compact) {
      DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_MID);
      dc.setPenWidth(5);
      dc.drawArc(x, y, radius - 7, direction, startAngle, endAngle);

      DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
      dc.setPenWidth(4);
      dc.drawArc(x, y, trackRadius, direction, startAngle, endAngle);
      return;
    }

    DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_MID);
    dc.setPenWidth(10);
    dc.drawArc(x, y, trackRadius - 6, direction, startAngle, endAngle);

    drawConeEdge(dc, x, y, trackRadius, model.minSunAzimuth - heading, DaylightTheme.SUN_CONE_RISE_EDGE);
    drawConeEdge(dc, x, y, trackRadius, model.maxSunAzimuth - heading, DaylightTheme.SUN_CONE_SET_EDGE);

    DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
    dc.setPenWidth(6);
    dc.drawArc(x, y, trackRadius, direction, startAngle, endAngle);

    drawHorizonTick(dc, x, y, trackRadius, model.minSunAzimuth - heading, DaylightTheme.SUN_GOLD);
    drawHorizonTick(dc, x, y, trackRadius, model.maxSunAzimuth - heading, DaylightTheme.SUN_CORAL);
  }

  private static function drawTrackRing(dc as Dc, x as Number, y as Number, trackRadius as Number, compact as Boolean) as Void {
    dc.setPenWidth(compact ? 3 : 5);
    DaylightTheme.ink(dc, DaylightTheme.TRACK);
    dc.drawCircle(x, y, trackRadius);
  }

  private static function drawConeEdge(dc as Dc, x as Number, y as Number, trackRadius as Number, bearing as Float, color as Number) as Void {
    var edge = DaylightTheme.point(x, y, trackRadius - 3, bearing);
    DaylightTheme.ink(dc, color);
    dc.setPenWidth(1);
    dc.drawLine(x, y, edge[0], edge[1]);
  }

  private static function drawFullRingSweep(dc as Dc, x as Number, y as Number, radius as Number, trackRadius as Number, compact as Boolean) as Void {
    DaylightTheme.ink(dc, DaylightTheme.SUN_CONE);
    dc.fillCircle(x, y, trackRadius);

    DaylightTheme.ink(dc, DaylightTheme.SUN_GLOW_MID);
    dc.setPenWidth(compact ? 5 : 10);
    dc.drawCircle(x, y, compact ? radius - 7 : trackRadius - 6);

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

    var haloR = compact ? 8 : 12;
    var orbR = compact ? 6 : 9;
    var coreR = compact ? 3 : 4;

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
