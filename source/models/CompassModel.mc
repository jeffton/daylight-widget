import Toybox.Time;
import Toybox.Lang;

(:glance)
class CompassModel {
  var currentDayLengthDisplay as String = "";
  var dayLengthChange as String = "";
  var currentDayDuration as Time.Duration = new Time.Duration(0);
  var minSunAzimuth as Float = 0.0f;
  var maxSunAzimuth as Float = 0.0f;
  var currentSunAzimuth as Float = 0.0f;
  var isAzimuthClockwise as Boolean = true;
  var currentSolarAltitude as Float = 0.0f;
  var currentSeason as SeasonModel.Season = SeasonModel.ZEN;
  var sunriseDisplay as String = "--:--";
  var sunsetDisplay as String = "--:--";
}
