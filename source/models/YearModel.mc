import Toybox.Lang;
import Toybox.Time;

class YearModel {
  var shortestDayOfYear as Number = 0;
  var longestDayOfYear as Number = 0;
  var currentDayOfYear as Number = 0;
  var daysInYear as Number = 0;

  var shortestDayDuration as Time.Duration = new Time.Duration(0);
  var longestDayDuration as Time.Duration = new Time.Duration(0);
  var currentDayDuration as Time.Duration = new Time.Duration(0);
  var monthStartDays as Array<Number> = [];
  var dayLengthSamples as Array<DayLengthSample> = [];
  var monthSeasons as Array<SeasonModel.Season> = [];
}
