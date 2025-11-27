import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Time;
import Toybox.WatchUi;

class YearCircleRenderer {

  var bitmaps as Bitmaps;

  function initialize(bitmaps as Bitmaps) {
    self.bitmaps = bitmaps;
  }

  function draw(dc as Dc, model as YearModel) as Void {
    var subscreen = WatchUi.getSubscreen();
    var centerX = subscreen.x + subscreen.width / 2;
    var centerY = subscreen.y + subscreen.height / 2;
    var size = (subscreen.width < subscreen.height) ? subscreen.width : subscreen.height;
    var radius = Math.floor(size / 2).toNumber();
    drawDayLengthChart(dc, model, centerX, centerY, radius);
    drawSeasonArcs(dc, model, centerX, centerY, radius);
    drawMonthIndicators(dc, model, centerX, centerY, radius);
    var angle = getAngleForDay(model, model.currentDayOfYear);
    drawNeedleGauge(dc, centerX, centerY, radius, angle);
  }

  private function drawDayLengthChart(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) {
    var samples = model.dayLengthSamples;
    var maxDuration = model.longestDayDuration.value();
    if (samples.size() == 0 || maxDuration <= 0) {
      return;
    }

    var polygonPoints = [];
    for (var idx = 0; idx < samples.size(); idx++) {
      var sample = samples[idx];
      var dayValue = sample.day;
      var duration = sample.duration;
      var durationValue = duration.value();
      var ratio = durationValue.toFloat() / maxDuration.toFloat();
      if (ratio < 0) {
        ratio = 0;
      } else if (ratio > 1) {
        ratio = 1;
      }

      var pointRadius = radius * ratio;
      var angle = Math.toRadians(getAngleForDay(model, dayValue));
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
    var angleRad = Math.toRadians(angle);

    var needleX = x - radius * Math.sin(angleRad);
    var needleY = y - radius * Math.cos(angleRad);

    var endRad = angleRad + Math.PI;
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

    dc.fillCircle(x, y, radius / 6);
  }

  private function drawMonthIndicators(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) {
    var innerRadius = radius - 4;
    dc.setPenWidth(2);
    for (var idx = 0; idx < model.monthStartDays.size(); idx++) {
      if (!shouldDrawMonthIndicator(model, idx)) {
        continue;
      }

      dc.setColor(getIndicatorColor(model, idx), Graphics.COLOR_TRANSPARENT);
      var angle = getAngleForDay(model, model.monthStartDays[idx]);
      var angleRad = Math.toRadians(angle);

      var outerX = x - radius * Math.sin(angleRad);
      var outerY = y - radius * Math.cos(angleRad);
      var innerX = x - innerRadius * Math.sin(angleRad);
      var innerY = y - innerRadius * Math.cos(angleRad);

      dc.drawLine(Math.round(innerX), Math.round(innerY), Math.round(outerX), Math.round(outerY));
    }
  }

  private function drawSeasonArcs(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number) as Void {
    var seasons = model.monthSeasons;
    var monthStartDays = model.monthStartDays;
    if (seasons.size() == 0 || seasons.size() != monthStartDays.size()) {
      return;
    }

    var monthEndDays = getMonthEndDays(model);
    var segments = buildSeasonSegments(seasons, monthStartDays, monthEndDays);
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.setPenWidth(4);
    for (var idx = 0; idx < segments.size(); idx++) {
      var segment = segments[idx];
      if (segment[:season] != SeasonModel.ZEN) {
        continue;
      }
      drawSeasonArc(dc, model, x, y, radius, segment[:start], segment[:end]);
    }
  }

  private function getMonthEndDays(model as YearModel) as Array<Number> {
    var endDays = [] as Array<Number>;
    var monthStarts = model.monthStartDays;
    for (var idx = 0; idx < monthStarts.size(); idx++) {
      if (idx == monthStarts.size() - 1) {
        endDays.add(model.daysInYear);
      } else {
        endDays.add(monthStarts[idx + 1] - 1);
      }
    }
    return endDays;
  }

  private function buildSeasonSegments(seasons as Array<SeasonModel.Season>, monthStartDays as Array<Number>, monthEndDays as Array<Number>) as Array<Dictionary> {
    var segments = [];
    var currentSegment = {
      :season => seasons[0],
      :start => monthStartDays[0],
      :end => monthEndDays[0]
    };

    for (var idx = 1; idx < seasons.size(); idx++) {
      if (seasons[idx] == currentSegment[:season]) {
        currentSegment[:end] = monthEndDays[idx];
      } else {
        segments.add(currentSegment);
        currentSegment = {
          :season => seasons[idx],
          :start => monthStartDays[idx],
          :end => monthEndDays[idx]
        };
      }
    }
    segments.add(currentSegment);

    if (segments.size() > 1 && segments[0][:season] == segments[segments.size() - 1][:season]) {
      var mergedSegments = [];
      var firstSegment = segments[0];
      var lastSegment = segments[segments.size() - 1];
      firstSegment[:start] = lastSegment[:start];
      mergedSegments.add(firstSegment);
      for (var idx2 = 1; idx2 < segments.size() - 1; idx2++) {
        mergedSegments.add(segments[idx2]);
      }
      return mergedSegments;
    }

    return segments;
  }

  private function drawSeasonArc(dc as Dc, model as YearModel, x as Number, y as Number, radius as Number, startDay as Number, endDay as Number) as Void {
    var daysInYear = model.daysInYear;
    if (daysInYear <= 0) {
      return;
    }

    var segmentLength = endDay - startDay + 1;
    if (endDay < startDay) {
      segmentLength = daysInYear - startDay + endDay + 1;
    } else if (segmentLength <= 0) {
      segmentLength = daysInYear;
    }

    var day = startDay;
    var lastPoint = getPointOnCircle(model, x, y, radius, day);
    for (var step = 1; step < segmentLength; step++) {
      day += 1;
      if (day > daysInYear) {
        day = 1;
      }
      var point = getPointOnCircle(model, x, y, radius, day);
      dc.drawLine(lastPoint[0], lastPoint[1], point[0], point[1]);
      lastPoint = point;
    }
  }

  private function getPointOnCircle(model as YearModel, x as Number, y as Number, radius as Number, day as Number) as Array<Number> {
    var angleRad = Math.toRadians(getAngleForDay(model, day));
    var pointX = x - radius * Math.sin(angleRad);
    var pointY = y - radius * Math.cos(angleRad);
    return [Math.round(pointX).toNumber(), Math.round(pointY).toNumber()];
  }

  private function shouldDrawMonthIndicator(model as YearModel, monthIndex as Number) as Boolean {
    var seasons = model.monthSeasons;
    var monthCount = model.monthStartDays.size();
    if (monthCount == 0 || seasons.size() != monthCount) {
      return true;
    }

    var previousIndex = (monthIndex + monthCount - 1) % monthCount;
    return seasons[monthIndex] == seasons[previousIndex];
  }

  private function getIndicatorColor(model as YearModel, monthIndex as Number) as Number {
    var seasons = model.monthSeasons;
    if (seasons.size() == model.monthStartDays.size() && seasons[monthIndex] == SeasonModel.ZEN) {
      return Graphics.COLOR_BLACK;
    }
    return Graphics.COLOR_WHITE;
  }

  private function getAngleForDay(model as YearModel, dayOfYear as Number) as Float {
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
}
