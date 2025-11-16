import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;

class YearView extends WatchUi.View {

  function initialize() {
    View.initialize();
  }

  // Load your resources here
  function onLayout(dc as Dc) as Void {
    // setLayout(Rez.Layouts.MainLayout(dc));
  }

  // Called when this View is brought to the foreground. Restore
  // the state of this View and prepare it to be shown. This includes
  // loading resources into memory.
  function onShow() as Void {
  }

  // Update the view
  function onUpdate(dc as Dc) as Void {
    View.onUpdate(dc);

    dc.drawText(
      0,
      0,
      Graphics.FONT_MEDIUM,
      "Hello",
      Graphics.TEXT_JUSTIFY_LEFT
    );
  }


  // Called when this View is removed from the screen. Save the
  // state of this View here. This includes freeing resources from
  // memory.
  function onHide() as Void {
  }
}
