import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.WatchUi;

class SunView extends SolarHeadingView {

  private var compassModel as CompassModel?;
  private var yearModel as YearModel?;
  private var seasonDial as SeasonDial;
  private var sunRiseIcon as BitmapResource;
  private var sunSetIcon as BitmapResource;

  function initialize(compass as CompassModel?, year as YearModel?) {
    SolarHeadingView.initialize();
    compassModel = compass;
    yearModel = year;
    seasonDial = new SeasonDial();
    sunRiseIcon = WatchUi.loadResource(Rez.Drawables.SunRise) as BitmapResource;
    sunSetIcon = WatchUi.loadResource(Rez.Drawables.SunSet) as BitmapResource;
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
    SolarDial.draw(dc, compass, 124, 184, 90, compassHeading, false);
    seasonDial.draw(dc, year, compass.currentSeason, 296, 178, 58);
    drawDayLengthBar(dc, year);
    drawSunEvents(dc, compass);
  }

  private function drawHeader(dc as Dc, compass as CompassModel) as Void {
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.drawText(195, 38, Graphics.FONT_LARGE, compass.currentDayLengthDisplay, DaylightTheme.CENTER);

    DaylightTheme.ink(dc, DaylightTheme.deltaColor(compass.dayLengthChange));
    dc.drawText(195, 70, Graphics.FONT_TINY, compass.dayLengthChange, DaylightTheme.CENTER);
  }

  private function drawDayLengthBar(dc as Dc, year as YearModel) as Void {
    var shortest = year.shortestDayDuration.value();
    var longest = year.longestDayDuration.value();
    var span = longest - shortest;
    if (span <= 0) {
      return;
    }

    var x = 92;
    var y = 296;
    var width = 206;
    var height = 8;
    var radius = 4;

    var elapsed = year.currentDayDuration.value() - shortest;
    var filled = elapsed <= 0 ? 0 : elapsed >= span ? width : Math.round(width * elapsed.toFloat() / span.toFloat()).toNumber();

    DaylightTheme.ink(dc, DaylightTheme.TRACK);
    dc.fillRoundedRectangle(x, y, width, height, radius);

    if (filled > 0) {
      dc.setClip(x, y, filled, height);
      DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
      dc.fillRoundedRectangle(x, y, width, height, radius);
      dc.clearClip();
    }

    var midX = x + width / 2;
    DaylightTheme.ink(dc, DaylightTheme.DIAL_RIM);
    dc.setPenWidth(2);
    dc.drawLine(midX, y - 3, midX, y + height + 2);

    var pipX = x + filled;
    var pipY = y + height / 2;
    DaylightTheme.ink(dc, Graphics.COLOR_BLACK);
    dc.fillCircle(pipX, pipY, 7);
    DaylightTheme.ink(dc, DaylightTheme.SUN_GOLD);
    dc.fillCircle(pipX, pipY, 5);
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.fillCircle(pipX, pipY, 2);
  }

  private function drawSunEvents(dc as Dc, compass as CompassModel) as Void {
    var y = 330;
    var font = Graphics.FONT_SMALL;
    var gap = 6;

    var riseTextWidth = dc.getTextWidthInPixels(compass.sunriseDisplay, font);
    var riseStartX = 183 - riseTextWidth - gap - sunRiseIcon.getWidth();
    dc.drawBitmap(riseStartX, y - sunRiseIcon.getHeight() / 2, sunRiseIcon);
    DaylightTheme.ink(dc, DaylightTheme.SUN_GOLD);
    dc.drawText(riseStartX + sunRiseIcon.getWidth() + gap, y, font, compass.sunriseDisplay, DaylightTheme.LEFT);

    DaylightTheme.ink(dc, DaylightTheme.DIAL_RIM);
    dc.setPenWidth(2);
    dc.drawLine(195, y - 9, 195, y + 9);

    var setStartX = 207;
    dc.drawBitmap(setStartX, y - sunSetIcon.getHeight() / 2, sunSetIcon);
    DaylightTheme.ink(dc, DaylightTheme.SUN_AMBER);
    dc.drawText(setStartX + sunSetIcon.getWidth() + gap, y, font, compass.sunsetDisplay, DaylightTheme.LEFT);
  }
}
