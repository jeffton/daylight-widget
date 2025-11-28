import Toybox.Time;
import Toybox.Position;
import Toybox.Lang;

(:glance)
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
  var sunTrack as SunTrack = new SunTrack(0.0f, 0.0f);
  var currentSunAzimuth as Float = 0.0f;
  var isAzimuthClockwise as Boolean = true;
  var solarPosition as SolarPosition = new SolarPosition(0.0f, 0.0f, 0.0f, 0.0f);
}
