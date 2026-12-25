import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class SeasonDial {
  private var beachIcon as BitmapResource;
  private var beachDimIcon as BitmapResource;
  private var zenIcon as BitmapResource;
  private var zenDimIcon as BitmapResource;

  function initialize() {
    beachIcon = WatchUi.loadResource(Rez.Drawables.BeachSeason) as BitmapResource;
    beachDimIcon = WatchUi.loadResource(Rez.Drawables.BeachSeasonDim) as BitmapResource;
    zenIcon = WatchUi.loadResource(Rez.Drawables.ZenSeason) as BitmapResource;
    zenDimIcon = WatchUi.loadResource(Rez.Drawables.ZenSeasonDim) as BitmapResource;
  }

  function draw(dc as Dc, model as YearModel, season as SeasonModel.Season, x as Number, y as Number, radius as Number) as Void {
    DaylightTheme.ink(dc, DaylightTheme.DIAL_BG);
    dc.fillCircle(x, y, radius);

    drawDayLengthCurve(dc, model, x, y, radius - 9);
    drawMonths(dc, model, x, y, radius - 1);
    drawNeedle(dc, model, season, x, y, radius - 1);
    drawSeasonIcons(dc, season, x, y, radius);
  }

  private function drawDayLengthCurve(dc as Dc, model as YearModel, x as Number, y as Number, maxRadius as Number) as Void {
    var longest = model.longestDayDuration.value();
    var samples = model.dayLengthSamples;
    if (longest <= 0 || samples.size() < 3) {
      return;
    }

    var outerPoints = [] as Array<[Number, Number]>;
    var innerPoints = [] as Array<[Number, Number]>;
    var durations = [] as Array<Number>;
    for (var i = 0; i < samples.size(); i++) {
      var sample = samples[i];
      var duration = sample.duration.value();
      var ratio = duration >= longest ? 1.0f : duration.toFloat() / longest.toFloat();
      var bearing = getBearing(model, sample.day);
      outerPoints.add(DaylightTheme.point(x, y, maxRadius * ratio, bearing));
      innerPoints.add(DaylightTheme.point(x, y, maxRadius * ratio * 0.66f, bearing));
      durations.add(duration);
    }

    DaylightTheme.ink(dc, DaylightTheme.YEAR_FILL);
    dc.fillPolygon(outerPoints);

    DaylightTheme.ink(dc, DaylightTheme.YEAR_FILL_INNER);
    dc.fillPolygon(innerPoints);

    if (SeasonCalculator.BEACH_SEASON_THRESHOLD_SECONDS < longest) {
      var thresholdRadius = Math.round(maxRadius * SeasonCalculator.BEACH_SEASON_THRESHOLD_SECONDS.toFloat() / longest.toFloat()).toNumber();
      if (thresholdRadius > 6) {
        DaylightTheme.ink(dc, DaylightTheme.THRESHOLD_RING);
        dc.setPenWidth(1);
        dc.drawCircle(x, y, thresholdRadius);
      }
    }

    dc.setPenWidth(2);
    var count = outerPoints.size();
    for (var i = 0; i < count; i++) {
      var prevIndex = (i == 0) ? count - 1 : i - 1;
      var prev = outerPoints[prevIndex];
      var point = outerPoints[i];
      var avgDuration = (durations[prevIndex] + durations[i]) / 2;
      var isBeach = avgDuration >= SeasonCalculator.BEACH_SEASON_THRESHOLD_SECONDS;
      DaylightTheme.ink(dc, isBeach ? DaylightTheme.BEACH_CURVE : DaylightTheme.ZEN_CURVE);
      dc.drawLine(prev[0], prev[1], point[0], point[1]);
    }
  }

  private function drawMonths(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) as Void {
    var starts = model.monthStartDays;
    dc.setPenWidth(7);
    for (var i = 0; i < starts.size(); i++) {
      var start = starts[i];
      var end = (i == starts.size() - 1) ? model.daysInYear + 1 : starts[i + 1];
      var isBeach = model.monthSeasons[i] == SeasonModel.BEACH;
      DaylightTheme.ink(dc, isBeach ? DaylightTheme.BEACH_ARC : DaylightTheme.ZEN_ARC);
      var startAngle = Math.round(AngleUtils.normalizeAngle(90.0f - getBearing(model, start) - 2.0f)).toNumber() % 360;
      var endAngle = Math.round(AngleUtils.normalizeAngle(90.0f - getBearing(model, end) + 2.0f)).toNumber() % 360;
      if (startAngle != endAngle) {
        dc.drawArc(x, y, radius, Graphics.ARC_CLOCKWISE, startAngle, endAngle);
      }
    }
  }

  private function drawNeedle(dc as Dc, model as YearModel, season as SeasonModel.Season, x as Number, y as Number, radius as Number) as Void {
    var bearing = getBearing(model, model.currentDayOfYear);
    var tip = DaylightTheme.point(x, y, radius - 5, bearing);
    var tailLeft = DaylightTheme.point(x, y, radius * 0.28f, bearing + 165.0f);
    var tailRight = DaylightTheme.point(x, y, radius * 0.28f, bearing + 195.0f);

    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.fillPolygon([tip, tailLeft, tailRight]);

    var marker = DaylightTheme.point(x, y, radius, bearing);
    var accent = (season == SeasonModel.BEACH) ? DaylightTheme.SUN_GOLD : DaylightTheme.ZEN_CURVE;
    var core = (season == SeasonModel.BEACH) ? DaylightTheme.SUN_CORE : DaylightTheme.NIGHT_CORE;

    DaylightTheme.ink(dc, Graphics.COLOR_BLACK);
    dc.fillCircle(marker[0], marker[1], 6);
    DaylightTheme.ink(dc, accent);
    dc.fillCircle(marker[0], marker[1], 4);
    DaylightTheme.ink(dc, core);
    dc.fillCircle(marker[0], marker[1], 2);

    DaylightTheme.ink(dc, accent);
    dc.fillCircle(x, y, 5);
    DaylightTheme.ink(dc, DaylightTheme.DIAL_BG);
    dc.fillCircle(x, y, 2);
  }

  private function drawSeasonIcons(dc as Dc, season as SeasonModel.Season, x as Number, y as Number, radius as Number) as Void {
    var isBeach = season == SeasonModel.BEACH;
    var offset = radius + 30;
    var topY = y - offset;
    var bottomY = y + offset;

    if (isBeach) {
      drawIconHalo(dc, x, topY, DaylightTheme.BEACH_HALO_BG, DaylightTheme.BEACH_ARC);
    } else {
      drawIconHalo(dc, x, bottomY, DaylightTheme.ZEN_HALO_BG, DaylightTheme.ZEN_ARC);
    }

    var topBitmap = isBeach ? beachIcon : beachDimIcon;
    var bottomBitmap = isBeach ? zenDimIcon : zenIcon;
    dc.drawBitmap(x - topBitmap.getWidth() / 2, topY - topBitmap.getHeight() / 2, topBitmap);
    dc.drawBitmap(x - bottomBitmap.getWidth() / 2, bottomY - bottomBitmap.getHeight() / 2, bottomBitmap);
  }

  private function drawIconHalo(dc as Dc, x as Number, y as Number, fill as Number, ring as Number) as Void {
    DaylightTheme.ink(dc, fill);
    dc.fillCircle(x, y, 22);
    DaylightTheme.ink(dc, ring);
    dc.setPenWidth(2);
    dc.drawCircle(x, y, 22);
  }

  private function getBearing(model as YearModel, day as Number) as Float {
    return (day - model.longestDayOfYear) * 360.0f / model.daysInYear;
  }
}
