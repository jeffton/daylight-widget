import Toybox.Graphics;
import Toybox.WatchUi;

(:glance)
class YearGlanceView extends WatchUi.GlanceView {
  function initialize() {
    GlanceView.initialize();
  }

  // Load your resources here
  function onLayout(dc as Dc) as Void {
    // setLayout(Rez.Layouts.MainLayout(dc));
  }

  // Called when this View is brought to the foreground. Restore
  // the state of this View and prepare it to be shown. This includes
  // loading resources into memory.
  function onShow() as Void {}

  // Update the view
  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    dc.drawText(0, 0, Graphics.FONT_MEDIUM, "Hello", Graphics.TEXT_JUSTIFY_LEFT);

    // var isPhoneConnected = System.getDeviceSettings().phoneConnected;
    // var title = "GRINDEN";
    // var status = isPhoneConnected ? "VÄLJ FÖR ÖPPNING" : "INGEN ANSLUTNING";

    // var margin = 4;
    // var glanceFontHeight = dc.getFontHeight(Graphics.FONT_GLANCE);

    // dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    // dc.drawText(margin, margin, Graphics.FONT_GLANCE, title, Graphics.TEXT_JUSTIFY_LEFT);
    // dc.drawText(margin, dc.getHeight() - margin - glanceFontHeight, Graphics.FONT_GLANCE, status, Graphics.TEXT_JUSTIFY_LEFT);
  }

  // Called when this View is removed from the screen. Save the
  // state of this View here. This includes freeing resources from
  // memory.
  function onHide() as Void {}
}
