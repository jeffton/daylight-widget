import Toybox.Lang;
import Toybox.Time;

(:glance)
class Model {

  var shortestDayOfYear as Number = 0;
  var longestDayOfYear as Number = 0;
  var currentDayOfYear as Number = 0;
  var daysInYear as Number = 0;
  var currentDate as Number = 0;
  var currentMonth as String = "";
  var dayLengthChange as String = "";
  var currentDayLengthDisplay as String = "";
  var minSunAzimuth as Number = 0;
  var maxSunAzimuth as Number = 0;
  var currentSunAzimuth as Number = 0;
  var azimuthDirection as String = "";
  var currentSolarAltitude as Number = 0;
  var maxSolarAltitude as Number = 0;

  var shortestDayDuration as Time.Duration = new Time.Duration(0);
  var longestDayDuration as Time.Duration = new Time.Duration(0);
  var currentDayDuration as Time.Duration = new Time.Duration(0);
  var monthStartDays as Array<Number> = [];
  var dayLengthSamples as Array<Lang.Dictionary> = [];
  
}
