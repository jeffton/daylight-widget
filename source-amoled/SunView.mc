import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

class SunView extends SolarHeadingView {

  private var compassModel as CompassModel?;
  private var yearModel as YearModel?;

  function initialize(compass as CompassModel?, year as YearModel?) {
    SolarHeadingView.initialize();
    compassModel = compass;
    yearModel = year;
  }

  function onUpdate(dc as Dc) as Void {
    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();
    dc.setAntiAlias(true);

    var compass = compassModel;
    var year = yearModel;
    if (compass == null || year == null) {
      DaylightTheme.ink(dc, DaylightTheme.MUTED);
      dc.drawText(195, 195, Graphics.FONT_MEDIUM, "Ingen position", DaylightTheme.CENTER);
      return;
    }

    drawHeader(dc, compass);
    SolarDial.draw(dc, compass, 129, 187, 83, compassHeading, false);
    SeasonDial.draw(dc, year, 295, 188, 58);

    DaylightTheme.ink(dc, DaylightTheme.MUTED);
    dc.drawText(295, 262, Graphics.FONT_XTINY, "SEASONS", DaylightTheme.CENTER);
    drawDayLengthBar(dc, year);
    drawSunEvent(dc, 135, "SUNRISE", compass.sunriseDisplay, DaylightTheme.SUN);
    drawSunEvent(dc, 255, "SUNSET", compass.sunsetDisplay, DaylightTheme.DAY);
  }

  private function drawHeader(dc as Dc, compass as CompassModel) as Void {
    DaylightTheme.ink(dc, DaylightTheme.MUTED);
    dc.drawText(195, 35, Graphics.FONT_XTINY, "DAYLIGHT", DaylightTheme.CENTER);
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.drawText(195, 65, Graphics.FONT_LARGE, compass.currentDayLengthDisplay, DaylightTheme.CENTER);
    DaylightTheme.ink(dc, DaylightTheme.SUN);
    dc.drawText(195, 94, Graphics.FONT_XTINY, compass.dayLengthChange + " vs yesterday", DaylightTheme.CENTER);
  }

  private function drawDayLengthBar(dc as Dc, year as YearModel) as Void {
    var shortest = year.shortestDayDuration.value();
    var span = year.longestDayDuration.value() - shortest;
    if (span <= 0) {
      return;
    }

    var elapsed = year.currentDayDuration.value() - shortest;
    var x = 89;
    var width = 212;
    var filled = elapsed <= 0 ? 0 : elapsed >= span ? width : Math.round(width * elapsed.toFloat() / span).toNumber();
    dc.setPenWidth(4);
    DaylightTheme.ink(dc, DaylightTheme.TRACK);
    dc.drawLine(x, 282, x + width, 282);
    DaylightTheme.ink(dc, DaylightTheme.SUN);
    dc.drawLine(x, 282, x + filled, 282);
    dc.fillCircle(x + filled, 282, 4);
  }

  private function drawSunEvent(dc as Dc, x as Number, label as String, time as String, color as Number) as Void {
    DaylightTheme.ink(dc, DaylightTheme.MUTED);
    dc.drawText(x, 305, Graphics.FONT_XTINY, label, DaylightTheme.CENTER);
    DaylightTheme.ink(dc, color);
    dc.drawText(x, 331, Graphics.FONT_NUMBER_MILD, time, DaylightTheme.CENTER);
  }
}
