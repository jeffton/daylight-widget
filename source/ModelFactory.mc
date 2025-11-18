import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Math;
import Toybox.Lang;

(:glance)
class ModelFactory {

  function buildModel() as Model {
    var today = Time.today();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var daysInYear = isLeapYear(year) ? 366 : 365;

    var secondsFromYearStart = (currentDayOfYear - 1) * Gregorian.SECONDS_PER_DAY;
    var startOfYear = today.subtract(new Time.Duration(secondsFromYearStart));
    var here = Position.getInfo().position;
    var dayDuration = new Time.Duration(Gregorian.SECONDS_PER_DAY);

    var shortestDayMinutes = Gregorian.SECONDS_PER_DAY / 60;
    var longestDayMinutes = 0;
    var currentDayMinutes = 0;
    var shortestDayOfYear = currentDayOfYear;
    var longestDayOfYear = currentDayOfYear;

    var dayMoment = startOfYear;
    for (var dayIndex = 1; dayIndex <= daysInYear; dayIndex++) {
      var sunrise = Weather.getSunrise(here, dayMoment);
      var sunset = Weather.getSunset(here, dayMoment);
      var daylightMinutes = getDaylightMinutes(sunrise, sunset);

      if (dayIndex == currentDayOfYear) {
        currentDayMinutes = daylightMinutes;
      }

      if (daylightMinutes < shortestDayMinutes) {
        shortestDayMinutes = daylightMinutes;
        shortestDayOfYear = dayIndex;
      }

      if (daylightMinutes > longestDayMinutes) {
        longestDayMinutes = daylightMinutes;
        longestDayOfYear = dayIndex;
      }

      dayMoment = dayMoment.add(dayDuration);
    }

    return new Model(
      shortestDayOfYear,
      longestDayOfYear,
      currentDayOfYear,
      daysInYear,
      shortestDayMinutes,
      longestDayMinutes,
      currentDayMinutes
    );
  }

  private function getDaylightMinutes(sunrise as Moment?, sunset as Moment?) as Number {
    if (sunrise == null && sunset == null) {
      return Gregorian.SECONDS_PER_DAY / 60;
    }
    if (sunrise == null || sunset == null) {
      return 0;
    }

    var seconds = sunset.value().toFloat() - sunrise.value().toFloat();
    if (seconds < 0) {
      seconds = 0;
    }
    return Math.round(seconds / 60.0).toNumber();
  }

  private function getDayOfYear(year as Number, month as Number, day as Number) as Number {
    var monthLengths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (isLeapYear(year)) {
      monthLengths[1] = 29;
    }

    var dayOfYear = day;
    for (var idx = 0; idx < month - 1; idx++) {
      dayOfYear += monthLengths[idx];
    }
    return dayOfYear;
  }

  private function isLeapYear(year as Number) as Boolean {
    if (year % 400 == 0) {
      return true;
    }
    if (year % 100 == 0) {
      return false;
    }
    return year % 4 == 0;
  }
}
