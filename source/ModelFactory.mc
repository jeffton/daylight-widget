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
    var now = Time.now();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var daysInYear = isLeapYear(year) ? 366 : 365;

    var positionInfo = Position.getInfo();
    if (positionInfo.position == null) {
      return null;
    }
    var here = positionInfo.position;
    var latLon = here.toDegrees();
    var latitude = latLon[0].toFloat();
    var longitude = latLon[1].toFloat();

    var sunriseToday = Weather.getSunrise(here, today);
    var sunsetToday = Weather.getSunset(here, today);
    if (sunriseToday == null || sunsetToday == null) {
      return null;
    }
    var currentDayDuration = getDaylightDuration(sunriseToday, sunsetToday);

    var yesterdayMoment = today.subtract(new Time.Duration(Gregorian.SECONDS_PER_DAY));
    var previousDayDuration = calculateDaylightDurationForMoment(here, yesterdayMoment);

    var secondsFromYearStart = (currentDayOfYear - 1) * Gregorian.SECONDS_PER_DAY;
    var startOfYear = today.subtract(new Time.Duration(secondsFromYearStart));

    var shortestDayDuration = null;
    var longestDayDuration = null;
    var shortestDayOfYear = currentDayOfYear;
    var longestDayOfYear = currentDayOfYear;

    var solsticeDayIndices = getSolsticeDayIndices(year);
    for (var idx = 0; idx < solsticeDayIndices.size(); idx++) {
      var dayIndex = solsticeDayIndices[idx];
      var dayMoment = startOfYear.add(new Time.Duration((dayIndex - 1) * Gregorian.SECONDS_PER_DAY));
      var daylightDuration = calculateDaylightDurationForMoment(here, dayMoment);
      if (daylightDuration == null) {
        continue;
      }

      if (shortestDayDuration == null || daylightDuration.compare(shortestDayDuration) < 0) {
        shortestDayDuration = daylightDuration;
        shortestDayOfYear = dayIndex;
      }

      if (longestDayDuration == null || daylightDuration.compare(longestDayDuration) > 0) {
        longestDayDuration = daylightDuration;
        longestDayOfYear = dayIndex;
      }
    }

    if (shortestDayDuration == null) {
      shortestDayDuration = currentDayDuration;
    }
    if (longestDayDuration == null) {
      longestDayDuration = currentDayDuration;
    }

    var solarPosition = SolarCalculator.calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition["declination"].toFloat();
    var hourAngle = solarPosition["hourAngle"].toFloat();
    var sunTrack = SolarCalculator.calculateSunriseSunsetAzimuth(latitude, declination);
    var currentSunAzimuth = SolarCalculator.calculateSunAzimuth(latitude, declination, hourAngle).toNumber();
    var azimuthDirection = getAzimuthDirection(latitude);

    var model = new Model();
    model.shortestDayOfYear = shortestDayOfYear;
    model.longestDayOfYear = longestDayOfYear;
    model.currentDayOfYear = currentDayOfYear;
    model.daysInYear = daysInYear;
    model.shortestDayDuration = shortestDayDuration;
    model.longestDayDuration = longestDayDuration;
    model.currentDayDuration = currentDayDuration;
    model.currentDayLengthDisplay = formatDayLengthString(currentDayDuration);
    model.dayLengthChange = formatDayLengthChange(currentDayDuration, previousDayDuration);
    model.currentSunAzimuth = currentSunAzimuth;
    model.currentSolarAltitude = solarPosition["altitude"];
    model.maxSolarAltitude = solarPosition["maxAltitude"];
    model.minSunAzimuth = sunTrack["sunrise"];
    model.maxSunAzimuth = sunTrack["sunset"];
    model.azimuthDirection = azimuthDirection;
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

  private static function getDayLengthSamples(startOfYear as Moment, here, daysInYear as Number) as Array<Lang.Dictionary> {
    var samples = [];
    var dayIndex = 1;
    while (dayIndex <= daysInYear) {
      addDayLengthSample(samples, startOfYear, here, dayIndex);
      dayIndex += 10;
    }

    if (samples.size() == 0 || samples[samples.size() - 1]["day"] != daysInYear) {
      addDayLengthSample(samples, startOfYear, here, daysInYear);
    }

    return samples;
  }

  private static function addDayLengthSample(samples as Array<Lang.Dictionary>, startOfYear as Moment, here, dayOfYear as Number) as Void {
    var sample = buildDayLengthSample(startOfYear, here, dayOfYear);
    if (sample != null) {
      samples.add(sample);
    }
  }

  private static function buildDayLengthSample(startOfYear as Moment, here, dayOfYear as Number) as Lang.Dictionary? {
    var dayMoment = startOfYear.add(new Time.Duration((dayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var daylightDuration = calculateDaylightDurationForMoment(here, dayMoment);
    if (daylightDuration == null) {
      return null;
    }
    return {
      "day" => dayOfYear,
      "duration" => daylightDuration
    };
  }

  private static function formatDayLengthChange(currentDuration as Time.Duration, previousDuration as Time.Duration?) as String {
    if (previousDuration == null) {
      return "0 m 00";
    }

    var comparison = currentDuration.compare(previousDuration);
    if (comparison == 0) {
      return "0 m 00";
    }
    var sign = (comparison > 0) ? "+ " : "- ";
    var magnitudeSeconds = currentDuration.subtract(previousDuration).value();
    var roundedSeconds = Math.round(magnitudeSeconds).toNumber();
    var minutes = roundedSeconds / 60;
    var seconds = roundedSeconds % 60;
    if (seconds == 60) {
      seconds = 0;
      minutes += 1;
    }
    var secondStr = seconds.toString();
    if (seconds < 10) {
      secondStr = "0" + secondStr;
    }
    return sign + minutes.toString() + " m " + secondStr;
  }

  private static function formatDayLengthString(duration as Time.Duration) as String {
    var totalSeconds = duration.value();
    var hours = Math.floor(totalSeconds / 3600.0).toNumber();
    var remainingSeconds = totalSeconds - hours * 3600.0;
    var minutes = Math.round(remainingSeconds / 60.0).toNumber();
    if (minutes == 60) {
      hours += 1;
      minutes = 0;
    }
    var minuteStr = minutes.toString();
    if (minutes < 10) {
      minuteStr = "0" + minuteStr;
    }
    return hours.toString() + " t " + minuteStr;
  }

  private static function calculateDaylightDurationForMoment(here, moment as Moment) as Time.Duration? {
    var sunrise = Weather.getSunrise(here, moment);
    var sunset = Weather.getSunset(here, moment);
    if (sunrise == null || sunset == null) {
      return null;
    }
    return getDaylightDuration(sunrise, sunset);
  }

  private static function getDaylightDuration(sunrise as Moment, sunset as Moment) as Time.Duration {
    if (sunset.compare(sunrise) <= 0) {
      return new Time.Duration(0);
    }
    return sunset.subtract(sunrise);
  }

  private static function getAzimuthDirection(latitude as Float) as String {
    return (latitude >= 0) ? "clockwise" : "counterclockwise";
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
