import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

(:glance)
module DaylightTheme {
  const WHITE = 0xfff2dc;
  const MUTED = 0x9caec0;
  const TRACK = 0x344457;
  const SUN = 0xffd177;
  const DAY = 0xf3a54e;
  const NIGHT = 0x8dbfe6;
  const WINTER = 0x5ca4d3;
  const YEAR_FILL = 0x19314a;
  const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

  function ink(dc as Dc, color as Number) as Void {
    dc.setColor(color, Graphics.COLOR_TRANSPARENT);
  }

  function point(x as Number, y as Number, radius as Number, bearing as Numeric) as [Number, Number] {
    var radians = Math.toRadians(bearing);
    return [
      Math.round(x + radius * Math.sin(radians)).toNumber(),
      Math.round(y - radius * Math.cos(radians)).toNumber()
    ];
  }
}
