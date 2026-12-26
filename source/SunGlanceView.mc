import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class SunGlanceView extends WatchUi.GlanceView {

  private var compassModel as CompassModel?;
  private var beachSeasonBitmap as BitmapResource;
  private var zenSeasonBitmap as BitmapResource;

  function initialize() {
    GlanceView.initialize();
    beachSeasonBitmap = WatchUi.loadResource(Rez.Drawables.BeachSeasonGlance) as BitmapResource;
    zenSeasonBitmap = WatchUi.loadResource(Rez.Drawables.ZenSeasonGlance) as BitmapResource;
  }

  function onShow() as Void {
    GlanceView.onShow();
    compassModel = CompassModelFactory.buildModel();
  }

  function onUpdate(dc as Dc) as Void {
    dc.setAntiAlias(true);
    var centerY = dc.getHeight() / 2;

    if (compassModel == null) {
      compassModel = CompassModelFactory.buildModel();
    }

    var model = compassModel;
    if (model == null) {
      DaylightTheme.ink(dc, DaylightTheme.MUTED);
      dc.drawText(40, centerY, Graphics.FONT_SMALL, "Ingen position", DaylightTheme.LEFT);
      return;
    }

    var dialX = 54;
    var dialY = centerY + 5;
    var dialRadius = 29;
    SolarDial.draw(dc, model, dialX, dialY, dialRadius, 0.0f, true);

    var textX = 89;
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.drawText(textX, centerY - 19, Graphics.FONT_MEDIUM, model.currentDayLengthDisplay, DaylightTheme.LEFT);

    var seasonBitmap = (model.currentSeason == SeasonModel.BEACH) ? beachSeasonBitmap : zenSeasonBitmap;
    var bottomY = centerY + 19;
    dc.drawBitmap(textX - 2, bottomY - seasonBitmap.getHeight() / 2, seasonBitmap);

    var changeX = textX + seasonBitmap.getWidth() + 3;
    DaylightTheme.ink(dc, DaylightTheme.deltaColor(model.dayLengthChange));
    dc.drawText(changeX, bottomY, Graphics.FONT_XTINY, model.dayLengthChange, DaylightTheme.LEFT);
  }
}
