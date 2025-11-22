import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Math;

(:glance)
class SunGlanceView extends WatchUi.GlanceView {

  var compassModel as CompassModel?;
  var bitmaps as Bitmaps;
  var compassRenderer as CompassRenderer;

  function initialize() {
    GlanceView.initialize();
    bitmaps = new Bitmaps();
    compassRenderer = new CompassRenderer(bitmaps);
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

    drawDayLengthText(dc);
    drawCompass(dc);
  }

  function onHide() as Void {}

  private function ensureModel() as Void {
    if (compassModel == null) {
      compassModel = GlanceModelFactory.buildCompassModel();
    }
  }

  private function drawDayLengthText(dc as Dc) as Void {
    var margin = 4;
    var dayLengthFont = Graphics.FONT_GLANCE;
    var changeFont = Graphics.FONT_TINY;
    var textHeight = dc.getFontHeight(dayLengthFont) + dc.getFontHeight(changeFont) + 2;
    var startY = Math.floor((dc.getHeight() - textHeight) / 2).toNumber();
    dc.drawText(margin, startY, dayLengthFont, compassModel.currentDayLengthDisplay, Graphics.TEXT_JUSTIFY_LEFT);
    dc.drawText(margin, startY + dc.getFontHeight(dayLengthFont) + 2, changeFont, compassModel.dayLengthChange, Graphics.TEXT_JUSTIFY_LEFT);
  }

  private function drawCompass(dc as Dc) as Void {
    var margin = 6;
    var height = dc.getHeight();
    var width = dc.getWidth();
    var maxRadius = Math.floor((width - margin * 2) / 3).toNumber();
    var radius = Math.floor(height / 2 - margin).toNumber();
    if (radius > maxRadius) {
      radius = maxRadius;
    }
    if (radius < 18) {
      radius = 18;
    }
    var centerX = width - radius - margin;
    var centerY = Math.floor(height / 2).toNumber();
    compassRenderer.draw(dc, compassModel, 0.0f, centerX, centerY, radius);
  }

  private function drawNoDataMessage(dc as Dc) as Void {
    var centerX = dc.getWidth() / 2;
    var centerY = dc.getHeight() / 2;
    dc.drawText(centerX, centerY, Graphics.FONT_TINY, "Ingen position", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
  }
}
