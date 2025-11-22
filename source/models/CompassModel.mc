import Toybox.Time;
import Toybox.Lang;

(:glance)
class CompassModel {
  var currentDayLengthDisplay as String = "";
  var dayLengthChange as String = "";
  var currentDayDuration as Time.Duration = new Time.Duration(0);
  var minSunAzimuth as Number = 0;
  var maxSunAzimuth as Number = 0;
  var currentSunAzimuth as Number = 0;
  var azimuthDirection as String = "";
  var currentSolarAltitude as Number = 0;
}
