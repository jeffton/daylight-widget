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

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    drawYearCircle(dc);
    // drawDate(dc);
    // drawDayLengthText(dc);
    // drawDayLengthBar(dc);
  }

  function drawYearCircle(dc as Dc) {
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    var x = 60;
    var y = 119;
    var radius = 50;

    dc.setPenWidth(2);


    dc.drawCircle(x, y, radius);
  }


  // Called when this View is removed from the screen. Save the
  // state of this View here. This includes freeing resources from
  // memory.
  function onHide() as Void {
  }
}
