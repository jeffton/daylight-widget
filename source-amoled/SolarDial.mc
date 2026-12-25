import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

(:glance)
class SolarDial {
  static function draw(dc as Dc, model as CompassModel, x as Number, y as Number, radius as Number, heading as Float, compact as Boolean) as Void {
    var trackRadius = radius - (compact ? 3 : 7);
    dc.setPenWidth(compact ? 2 : 3);
    DaylightTheme.ink(dc, DaylightTheme.TRACK);
    dc.drawCircle(x, y, trackRadius);
    drawDayArc(dc, model, x, y, trackRadius, heading, compact ? 3 : 6);

    if (compact) {
      var north = DaylightTheme.point(x, y, trackRadius + 3, 0);
      DaylightTheme.ink(dc, DaylightTheme.MUTED);
      dc.fillCircle(north[0], north[1], 2);
    } else {
      drawCardinals(dc, x, y, radius - 25, heading);
    }

    var sun = DaylightTheme.point(x, y, trackRadius, model.currentSunAzimuth - heading);
    var isDay = model.currentSolarAltitude >= -0.833f;
    var sunRadius = compact ? 4 : 7;
    DaylightTheme.ink(dc, Graphics.COLOR_BLACK);
    dc.fillCircle(sun[0], sun[1], sunRadius + 2);
    DaylightTheme.ink(dc, isDay ? DaylightTheme.SUN : DaylightTheme.NIGHT);
    dc.fillCircle(sun[0], sun[1], sunRadius);

    if (!compact) {
      var altitude = Math.round(model.currentSolarAltitude).toNumber().toString();
      dc.drawText(x, y, Graphics.FONT_LARGE, altitude + "°", DaylightTheme.CENTER);
    }
  }

  private static function drawDayArc(dc as Dc, model as CompassModel, x as Number, y as Number, radius as Number, heading as Float, width as Number) as Void {
    var start = AngleUtils.normalizeAngle(90.0f - model.minSunAzimuth + heading).toNumber();
    var end = AngleUtils.normalizeAngle(90.0f - model.maxSunAzimuth + heading).toNumber();
    if (start == end) {
      return;
    }
    DaylightTheme.ink(dc, DaylightTheme.DAY);
    dc.setPenWidth(width);
    var direction = model.isAzimuthClockwise ? Graphics.ARC_CLOCKWISE : Graphics.ARC_COUNTER_CLOCKWISE;
    dc.drawArc(x, y, radius, direction, start, end);
  }

  private static function drawCardinals(dc as Dc, x as Number, y as Number, radius as Number, heading as Float) as Void {
    var labels = ["N", "E", "S", "W"];
    for (var i = 0; i < labels.size(); i++) {
      var point = DaylightTheme.point(x, y, radius, i * 90 - heading);
      DaylightTheme.ink(dc, i == 0 ? DaylightTheme.WHITE : DaylightTheme.MUTED);
      dc.drawText(point[0], point[1], Graphics.FONT_XTINY, labels[i], DaylightTheme.CENTER);
    }
  }
}
