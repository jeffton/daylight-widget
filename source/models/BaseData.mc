import Toybox.Time;
import Toybox.Lang;
import Toybox.Position;

class BaseData {
  var year as Number = 0;
  var location as Position.Location?;
  var latitude as Float = 0.0f;
  var currentDayOfYear as Number = 0;
  var daysInYear as Number = 0;
  var startOfYear as Moment = Time.now();
  var currentDayDuration as Time.Duration = new Time.Duration(0);
  var previousDayDuration as Time.Duration = new Time.Duration(0);
  var shortestDayDuration as Time.Duration = new Time.Duration(0);
  var longestDayDuration as Time.Duration = new Time.Duration(0);
  var shortestDayOfYear as Number = 0;
  var longestDayOfYear as Number = 0;
  var sunTrack as Lang.Dictionary = {};
  var currentSunAzimuth as Number = 0;
  var azimuthDirection as String = "";
  var solarPosition as Lang.Dictionary = {};
}
