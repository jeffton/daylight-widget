import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Math;
import Toybox.Lang;

(:glance)
class ModelFactory {

  static function buildModel() as Model? {
    var today = Time.today();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var daysInYear = isLeapYear(year) ? 366 : 365;

    var here = Position.getInfo().position;

    var currentDayMinutes = calculateDaylightMinutesForMoment(here, today);
    if (currentDayMinutes == null) {
      return null;
    }

    var yesterdayMoment = today.subtract(new Time.Duration(Gregorian.SECONDS_PER_DAY));
    var previousDayMinutes = calculateDaylightMinutesForMoment(here, yesterdayMoment);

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
      var daylightMinutes = calculateDaylightMinutesForMoment(here, dayMoment);

      if (shortestDayMinutes == null || daylightMinutes < shortestDayMinutes) {
        shortestDayMinutes = daylightMinutes;
        shortestDayOfYear = dayIndex;
      }

      if (longestDayMinutes == null || daylightMinutes > longestDayMinutes) {
        longestDayMinutes = daylightMinutes;
        longestDayOfYear = dayIndex;
      }
    }

    var model = new Model();
    model.shortestDayOfYear = shortestDayOfYear;
    model.longestDayOfYear = longestDayOfYear;
    model.currentDayOfYear = currentDayOfYear;
    model.daysInYear = daysInYear;
    model.currentDate = dateInfo.day;
    model.currentMonth = getMonthAbbreviation(dateInfo.month);
    model.shortestDayMinutes = shortestDayMinutes;
    model.longestDayMinutes = longestDayMinutes;
    model.currentDayMinutes = currentDayMinutes;
    model.currentDayLengthDisplay = formatDayLengthString(currentDayMinutes);
    model.dayLengthChange = formatDayLengthChange(currentDayMinutes, previousDayMinutes);
    model.monthStartDays = getMonthStartDays(year);
    model.dayLengthSamples = getDayLengthSamples(startOfYear, here, daysInYear);

    return model;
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

  private static function getDaylightMinutes(sunrise as Moment?, sunset as Moment?) as Number? {
    if (sunrise == null || sunset == null) {
      return null;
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

  private static function getMonthAbbreviation(monthNumber as Number) as String {
    var monthNames = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
    if (monthNumber <= 0 || monthNumber > monthNames.size()) {
      return "";
    }
    return monthNames[monthNumber - 1];
  }

  private static function getDayLengthSamples(startOfYear as Moment, here, daysInYear as Number) as Array<Lang.Dictionary> {
    var samples = [];
    var dayIndex = 1;
    while (dayIndex <= daysInYear) {
      samples.add(buildDayLengthSample(startOfYear, here, dayIndex));
      dayIndex += 10;
    }

    if (samples.size() == 0 || samples[samples.size() - 1]["day"] != daysInYear) {
      samples.add(buildDayLengthSample(startOfYear, here, daysInYear));
    }

    return samples;
  }

  private static function buildDayLengthSample(startOfYear as Moment, here, dayOfYear as Number) as Lang.Dictionary {
    var dayMoment = startOfYear.add(new Time.Duration((dayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var daylightMinutes = calculateDaylightMinutesForMoment(here, dayMoment);
    return {
      "day" => dayOfYear,
      "minutes" => daylightMinutes
    };
  }

  private static function formatDayLengthChange(currentMinutes as Number?, previousMinutes as Number?) as String {
    if (currentMinutes == null || previousMinutes == null) {
      return "";
    }
    var delta = currentMinutes - previousMinutes;
    if (delta == 0) {
      return "0 min";
    }
    var sign = (delta > 0) ? "+ " : "- ";
    var magnitude = delta;
    if (magnitude < 0) {
      magnitude = -magnitude;
    }
    return sign + magnitude + " min";
  }

  private static function formatDayLengthString(minutes as Number?) as String {
    if (minutes == null) {
      return "";
    }
    var totalMinutes = minutes.toNumber();
    var hours = Math.floor(totalMinutes / 60.0).toNumber();
    var remaining = (totalMinutes - hours * 60).toNumber();
    var minuteStr = remaining.toString();
    if (remaining < 10) {
      minuteStr = "0" + minuteStr;
    }
    return hours.toString() + " t " + minuteStr;
  }

  private static function calculateDaylightMinutesForMoment(here, moment as Moment) as Number? {
    var sunrise = Weather.getSunrise(here, moment);
    var sunset = Weather.getSunset(here, moment);
    return getDaylightMinutes(sunrise, sunset);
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
