import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class SunGlanceView extends WatchUi.GlanceView {

  private var compassModel as CompassModel?;
  private const DIAL_X = 54;
  private const DIAL_RADIUS = 29;
  private var seasonBitmap as BitmapResource?;
  private var bitmapSeason as SeasonModel.Season?;
  private var cone as Array<[Number, Number]>?;
  private var coneY as Number?;

  function initialize() {
    GlanceView.initialize();
  }

  function onShow() as Void {
    GlanceView.onShow();
    compassModel = CompassModelFactory.buildModel();
    cone = null;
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

    var dialY = centerY + 5;
    var points = cone;
    if (points == null || coneY != dialY) {
      points = SolarDial.buildCompactCone(model, DIAL_X, dialY, DIAL_RADIUS);
      cone = points;
      coneY = dialY;
    }
    SolarDial.drawWithCone(dc, model, DIAL_X, dialY, DIAL_RADIUS, 0.0f, true, points);

    var textX = 89;
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.drawText(textX, centerY - 19, Graphics.FONT_MEDIUM, model.currentDayLengthDisplay, DaylightTheme.LEFT);

    var seasonBitmap = iconForSeason(model.currentSeason);
    var bottomY = centerY + 19;
    dc.drawBitmap(textX - 2, bottomY - seasonBitmap.getHeight() / 2, seasonBitmap);

    var changeX = textX + seasonBitmap.getWidth() + 3;
    DaylightTheme.ink(dc, DaylightTheme.deltaColor(model.dayLengthChange));
    dc.drawText(changeX, bottomY, Graphics.FONT_XTINY, model.dayLengthChange, DaylightTheme.LEFT);
  }

  private function iconForSeason(season as SeasonModel.Season) as BitmapResource {
    var bitmap = seasonBitmap;
    if (bitmap == null || bitmapSeason != season) {
      var resource = season == SeasonModel.BEACH ? Rez.Drawables.BeachSeasonGlance : Rez.Drawables.ZenSeasonGlance;
      bitmap = WatchUi.loadResource(resource) as BitmapResource;
      seasonBitmap = bitmap;
      bitmapSeason = season;
    }
    return bitmap;
  }
}
