import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Math;
import Toybox.Lang;

(:glance)
class SunGlanceView extends WatchUi.GlanceView {

  var compassModel as CompassModel?;
  var overlayBitmap as BitmapResource;
  var beachSeasonBitmap as BitmapResource;
  var zenSeasonBitmap as BitmapResource;
  var compassRenderer as CompassRenderer;

  function initialize() {
    GlanceView.initialize();
    overlayBitmap = WatchUi.loadResource(Rez.Drawables.dither);
    beachSeasonBitmap = WatchUi.loadResource(Rez.Drawables.beachSeason);
    zenSeasonBitmap = WatchUi.loadResource(Rez.Drawables.zenSeason);
    compassRenderer = new CompassRenderer(overlayBitmap, true);
  }

  function onLayout(dc as Dc) as Void {}

  function onShow() as Void {
    GlanceView.onShow();
    ensureModel();
  }

  function onUpdate(dc as Dc) as Void {
    GlanceView.onUpdate(dc);
    ensureModel();

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    if (compassModel == null) {
      drawNoDataMessage(dc);
      return;
    }

    drawCompass(dc);
    drawDayLengthText(dc);
    drawSeasonBitmap(dc);
  }

  private function drawSeasonBitmap(dc as Dc) as Void {
    var bitmap = beachSeasonBitmap;
    if (compassModel.currentSeason == SeasonModel.ZEN) {
      bitmap = zenSeasonBitmap;
    }
    dc.drawBitmap(64, 15, bitmap);
  }

  function onHide() as Void {}

  private function ensureModel() as Void {
    if (compassModel == null) {
      compassModel = CompassModelFactory.buildModel();
    }
  }

  private function drawDayLengthText(dc as Dc) as Void {
    var margin = 4;
    var dayLengthFont = Graphics.FONT_GLANCE;
    var changeFont = Graphics.FONT_TINY;
    var textHeight = dc.getFontHeight(dayLengthFont) + dc.getFontHeight(changeFont) + 2;
    var startY = Math.floor((dc.getHeight() - textHeight) / 2).toNumber();
    var startX = dc.getWidth() - margin;
    dc.drawText(startX, startY, dayLengthFont, compassModel.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_RIGHT);
    dc.drawText(startX, startY + dc.getFontHeight(dayLengthFont) + 2, changeFont, compassModel.dayLengthChange, Graphics.TEXT_JUSTIFY_RIGHT);
  }

  private function drawCompass(dc as Dc) as Void {
    var margin = 6;
    var height = dc.getHeight();
    var radius = compassRadius(dc);
    var centerX = radius + margin;
    var centerY = Math.floor(height / 2).toNumber();
    compassRenderer.draw(dc, compassModel, 0.0f, centerX, centerY, radius, 5);
  }

  private function compassRadius(dc as Dc) as Number {
    var margin = 6;
    var height = dc.getHeight();
    var width = dc.getWidth();
    var maxRadius = Math.floor((width / 2 - margin * 2)).toNumber();
    var radius = Math.floor(height / 2 - margin).toNumber();
    if (radius > maxRadius) {
      radius = maxRadius;
    }
    if (radius < 18) {
      radius = 18;
    }
    return radius;
  }

  private function drawNoDataMessage(dc as Dc) as Void {
    var centerX = dc.getWidth() / 2;
    var centerY = dc.getHeight() / 2;
    dc.drawText(centerX, centerY, Graphics.FONT_TINY, "Ingen position", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
  }
}
