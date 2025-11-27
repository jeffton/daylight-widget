import Toybox.Math;
import Toybox.Lang;

(:glance)
class AngleUtils {

  static function normalizeAngle(angle as Float or Number) as Float {
    var normalized = angle - 360.0 * Math.floor(angle / 360.0);
    if (normalized < 0) {
      normalized += 360;
    }
    return normalized.toFloat();
  }
}
