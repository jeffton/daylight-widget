import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class SunGlanceView extends WatchUi.GlanceView {

  private var compassModel as CompassModel?;

  function initialize() {
    GlanceView.initialize();
  }

  function onShow() as Void {
    GlanceView.onShow();
    compassModel = CompassModelFactory.buildModel();
  }

  function onUpdate(dc as Dc) as Void {
    dc.setAntiAlias(true);
    var centerY = dc.getHeight() / 2;
    var radius = centerY < 29 ? centerY - 5 : 24;
    var dialX = dc.getWidth() / 2 - 110;
    var align = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

    if (compassModel == null) {
      compassModel = CompassModelFactory.buildModel();
    }

    var model = compassModel;
    if (model == null) {
      DaylightTheme.ink(dc, DaylightTheme.MUTED);
      dc.drawText(dialX - 17, centerY, Graphics.FONT_SMALL, "Ingen position", align);
      return;
    }

    SolarDial.draw(dc, model, dialX, centerY, radius, 0.0f, true);
    var textX = dialX + radius + 14;
    DaylightTheme.ink(dc, DaylightTheme.WHITE);
    dc.drawText(textX, centerY - 24, Graphics.FONT_SMALL, model.currentDayLengthDisplay, align);
    DaylightTheme.ink(dc, DaylightTheme.MUTED);
    dc.drawText(textX, centerY, Graphics.FONT_XTINY, model.dayLengthChange, align);

    var isBeach = model.currentSeason == SeasonModel.BEACH;
    DaylightTheme.ink(dc, isBeach ? DaylightTheme.SUN : DaylightTheme.NIGHT);
    dc.drawText(textX, centerY + 20, Graphics.FONT_XTINY, isBeach ? "BEACH" : "ZEN", align);
  }
}
