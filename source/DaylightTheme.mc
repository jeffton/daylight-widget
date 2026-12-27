import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

(:glance)
module DaylightTheme {
  const WHITE as Number = 0xF7FAFF;
  const MUTED as Number = 0x8CA5BD;
  const DIAL_BG as Number = 0x091422;
  const DIAL_RIM as Number = 0x1D3550;
  const TRACK as Number = 0x16273B;
  const TICK as Number = 0x2B4766;

  const SUN_CORE as Number = 0xFFF5CC;
  const SUN_GOLD as Number = 0xFFD054;
  const SUN_AMBER as Number = 0xFF9F2E;
  const SUN_CORAL as Number = 0xFF6B35;
  const SUN_CONE as Number = 0x322212;
  const SUN_CONE_RISE_EDGE as Number = 0x684E24;
  const SUN_CONE_SET_EDGE as Number = 0x683822;
  const SUN_GLOW_MID as Number = 0x6E3E0E;

  const BEACH_ARC as Number = 0xFFB02E;
  const BEACH_CURVE as Number = 0xFFD25A;
  const BEACH_HALO_BG as Number = 0x241606;

  const NIGHT_CORE as Number = 0xD6F0FF;
  const NIGHT_BLUE as Number = 0x4EA8FF;
  const NIGHT_GLOW as Number = 0x193B66;

  const ZEN_ARC as Number = 0x2FA8FF;
  const ZEN_CURVE as Number = 0x5CC8FF;
  const ZEN_HALO_BG as Number = 0x091D34;

  const YEAR_FILL as Number = 0x102842;
  const YEAR_FILL_INNER as Number = 0x173A5E;
  const THRESHOLD_RING as Number = 0x28496B;

  const GAIN as Number = 0x3CE088;
  const LOSS as Number = 0x5EB8FF;

  const CENTER as Number = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
  const LEFT as Number = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

  function ink(dc as Dc, color as Number) as Void {
    dc.setColor(color, Graphics.COLOR_TRANSPARENT);
  }

  function deltaColor(change as String) as Number {
    var prefix = change.substring(0, 1);
    if ("+".equals(prefix)) {
      return GAIN;
    }
    if ("-".equals(prefix)) {
      return LOSS;
    }
    return MUTED;
  }

  function point(x as Number, y as Number, radius as Numeric, bearing as Numeric) as [Number, Number] {
    var radians = Math.toRadians(bearing);
    return [
      Math.round(x + radius * Math.sin(radians)).toNumber(),
      Math.round(y - radius * Math.cos(radians)).toNumber()
    ];
  }
}
