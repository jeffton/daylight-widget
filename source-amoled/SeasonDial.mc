import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class SeasonDial {
  static function draw(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) as Void {
    drawDayLengthCurve(dc, model, x, y, radius - 8);
    drawMonths(dc, model, x, y, radius);

    var bearing = getBearing(model, model.currentDayOfYear);
    var today = DaylightTheme.point(x, y, radius + 1, bearing);
    var anchor = DaylightTheme.point(x, y, 13, bearing);
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.setPenWidth(2);
    dc.drawLine(anchor[0], anchor[1], today[0], today[1]);
    dc.fillCircle(today[0], today[1], 4);
  }

  private static function drawDayLengthCurve(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) as Void {
    var longest = model.longestDayDuration.value();
    var samples = model.dayLengthSamples;
    if (longest <= 0 || samples.size() < 3) {
      return;
    }

    var points = [] as Array<[Number, Number]>;
    for (var i = 0; i < samples.size(); i++) {
      var sample = samples[i];
      var duration = sample.duration.value();
      var durationRadius = duration >= longest ? radius : Math.round(radius * duration.toFloat() / longest).toNumber();
      points.add(DaylightTheme.point(x, y, durationRadius, getBearing(model, sample.day)));
    }
    DaylightTheme.ink(dc, DaylightTheme.YEAR_FILL);
    dc.fillPolygon(points);

    DaylightTheme.ink(dc, DaylightTheme.WINTER);
    dc.setPenWidth(2);
    var prev = points[points.size() - 1];
    for (var i = 0; i < points.size(); i++) {
      var point = points[i];
      dc.drawLine(prev[0], prev[1], point[0], point[1]);
      prev = point;
    }
  }

  private static function drawMonths(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) as Void {
    var starts = model.monthStartDays;
    dc.setPenWidth(3);
    for (var i = 0; i < starts.size(); i++) {
      var start = starts[i];
      var end = (i == starts.size() - 1) ? model.daysInYear + 1 : starts[i + 1];
      var isBeach = model.monthSeasons[i] == SeasonModel.BEACH;
      DaylightTheme.ink(dc, isBeach ? DaylightTheme.DAY : DaylightTheme.WINTER);
      var startAngle = AngleUtils.normalizeAngle(90.0f - getBearing(model, start) - 2);
      var endAngle = AngleUtils.normalizeAngle(90.0f - getBearing(model, end) + 2);
      dc.drawArc(x, y, radius, Graphics.ARC_CLOCKWISE, startAngle, endAngle);
    }
  }

  private static function getBearing(model as YearModel, day as Number) as Float {
    return (day - model.longestDayOfYear) * 360.0f / model.daysInYear;
  }
}
