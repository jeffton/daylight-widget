import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Math;
import Toybox.Lang;

(:glance)
class ModelFactory {

  static function buildModel() as Model {
    var today = Time.today();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var daysInYear = isLeapYear(year) ? 366 : 365;

    var here = Position.getInfo().position;
    var currentDayMinutes = getDaylightMinutes(
      Weather.getSunrise(here, today),
      Weather.getSunset(here, today)
    );

    var secondsFromYearStart = (currentDayOfYear - 1) * Gregorian.SECONDS_PER_DAY;
    var startOfYear = today.subtract(new Time.Duration(secondsFromYearStart));

    var shortestDayMinutes = null;
    var longestDayMinutes = null;
    var shortestDayOfYear = currentDayOfYear;
    var longestDayOfYear = currentDayOfYear;

    var solsticeDayIndices = getSolsticeDayIndices(year);
    for (var idx = 0; idx < solsticeDayIndices.size(); idx++) {
      var dayIndex = solsticeDayIndices[idx];
      var dayMoment = startOfYear.add(new Time.Duration((dayIndex - 1) * Gregorian.SECONDS_PER_DAY));
      var sunrise = Weather.getSunrise(here, dayMoment);
      var sunset = Weather.getSunset(here, dayMoment);
      var daylightMinutes = getDaylightMinutes(sunrise, sunset);

      if (shortestDayMinutes == null || daylightMinutes < shortestDayMinutes) {
        shortestDayMinutes = daylightMinutes;
        shortestDayOfYear = dayIndex;
      }

      if (longestDayMinutes == null || daylightMinutes > longestDayMinutes) {
        longestDayMinutes = daylightMinutes;
        longestDayOfYear = dayIndex;
      }
    }

    return new Model(
      shortestDayOfYear,
      longestDayOfYear,
      currentDayOfYear,
      daysInYear,
      shortestDayMinutes,
      longestDayMinutes,
      currentDayMinutes,
      getMonthStartDays(year)
    );
  }

  private static function getSolsticeDayIndices(year as Number) as Array<Number> {
    var days = [];
    var juneDays = [20, 21, 22];
    var decemberDays = [21, 22, 23];

    for (var idx = 0; idx < juneDays.size(); idx++) {
      days.add(getDayOfYear(year, 6, juneDays[idx]));
    }
    for (var idx2 = 0; idx2 < decemberDays.size(); idx2++) {
      days.add(getDayOfYear(year, 12, decemberDays[idx2]));
    }
    return days;
  }

  private static function getDaylightMinutes(sunrise as Moment?, sunset as Moment?) as Number {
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

  private static function getDayOfYear(year as Number, month as Number, day as Number) as Number {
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

  private static function getMonthStartDays(year as Number) as Array<Number> {
    var days = [];
    for (var month = 1; month <= 12; month++) {
      days.add(getDayOfYear(year, month, 1));
    }
    return days;
  }

  private static function isLeapYear(year as Number) as Boolean {
    if (year % 400 == 0) {
      return true;
    }
    if (year % 100 == 0) {
      return false;
    }
    return year % 4 == 0;
  }
}
