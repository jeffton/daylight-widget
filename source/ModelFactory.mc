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
    var currentDayDuration = getDaylightDuration(sunriseToday, sunsetToday);
    if (currentDayDuration == null) {
      return null;
    }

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

      if (shortestDayDuration == null || durationSeconds(daylightDuration) < durationSeconds(shortestDayDuration)) {
        shortestDayDuration = daylightDuration;
        shortestDayOfYear = dayIndex;
      }

      if (longestDayDuration == null || durationSeconds(daylightDuration) > durationSeconds(longestDayDuration)) {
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

    var solarPosition = calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition["declination"].toFloat();
    var hourAngle = solarPosition["hourAngle"].toFloat();
    var sunTrack = calculateSunriseSunsetAzimuth(latitude, declination);
    var currentSunAzimuth = calculateSunAzimuth(latitude, declination, hourAngle).toNumber();
    var azimuthDirection = getAzimuthDirection(latitude);

    var model = new Model();
    model.shortestDayOfYear = shortestDayOfYear;
    model.longestDayOfYear = longestDayOfYear;
    model.currentDayOfYear = currentDayOfYear;
    model.daysInYear = daysInYear;
    model.currentDate = dateInfo.day;
    model.currentMonth = getMonthAbbreviation(today);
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

  private static function getMonthAbbreviation(moment as Moment) as String {
    var info = Gregorian.info(moment, Time.FORMAT_MEDIUM);
    return info.month.toUpper();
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

    var delta = durationSeconds(currentDuration) - durationSeconds(previousDuration);
    if (delta == 0) {
      return "0 m 00";
    }
    var sign = (delta > 0) ? "+ " : "- ";
    var magnitudeSeconds = absFloat(delta.toFloat());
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
    var totalSeconds = durationSeconds(duration);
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
    return getDaylightDuration(sunrise, sunset);
  }

  private static function getDaylightDuration(sunrise as Moment?, sunset as Moment?) as Time.Duration? {
    var seconds = getDaylightSeconds(sunrise, sunset);
    if (seconds == null) {
      return null;
    }
    return secondsToDuration(seconds);
  }

  private static function getDaylightSeconds(sunrise as Moment?, sunset as Moment?) as Float? {
    if (sunrise == null || sunset == null) {
      return null;
    }
    var seconds = sunset.value().toFloat() - sunrise.value().toFloat();
    if (seconds < 0) {
      seconds = 0;
    }
    return seconds;
  }

  private static function secondsToDuration(seconds as Float) as Time.Duration {
    return new Time.Duration(Math.round(seconds).toNumber());
  }

  private static function durationSeconds(duration as Time.Duration) as Float {
    return duration.value().toFloat();
  }

  static function calculateSolarPosition(moment as Moment, latitude as Float, longitude as Float) as Lang.Dictionary {
    var jd = moment.value().toFloat() / 86400.0 + 2440587.5;
    var T = (jd - 2451545.0) / 36525.0;

    var L0 = normalizeDegrees(280.46646 + T * (36000.76983 + 0.0003032 * T));
    var M = 357.52911 + T * (35999.05029 - 0.0001537 * T);

    var c = Math.sin(Math.toRadians(M)) * (1.914602 - T * (0.004817 + 0.000014 * T))
      + Math.sin(Math.toRadians(2 * M)) * (0.019993 - 0.000101 * T)
      + Math.sin(Math.toRadians(3 * M)) * 0.000289;
    var trueLongitude = L0 + c;

    var omega = 125.04 - 1934.136 * T;
    var lambda = trueLongitude - 0.00569 - 0.00478 * Math.sin(Math.toRadians(omega));

    var epsilon0 = 23 + (26 + (21.448 - T * (46.815 + T * (0.00059 - T * 0.001813))) / 60.0) / 60.0;
    var epsilon = epsilon0 + 0.00256 * Math.cos(Math.toRadians(omega));
    var eccent = 0.016708634 - T * (0.000042037 + 0.0000001267 * T);

    var declination = Math.toDegrees(Math.asin(Math.sin(Math.toRadians(epsilon)) * Math.sin(Math.toRadians(lambda))));

    var rightAscension = Math.toDegrees(Math.atan2(Math.cos(Math.toRadians(epsilon)) * Math.sin(Math.toRadians(lambda)), Math.cos(Math.toRadians(lambda))));
    rightAscension = normalizeDegrees(rightAscension);

    var y = Math.pow(Math.tan(Math.toRadians(epsilon / 2.0)), 2);
    var eqTime = 4.0 * Math.toDegrees(
      y * Math.sin(2.0 * Math.toRadians(L0))
      - 2.0 * eccent * Math.sin(Math.toRadians(M))
      + 4.0 * eccent * y * Math.sin(Math.toRadians(M)) * Math.cos(2.0 * Math.toRadians(L0))
      - 0.5 * y * y * Math.sin(4.0 * Math.toRadians(L0))
      - 1.25 * eccent * eccent * Math.sin(2.0 * Math.toRadians(M))
    );
    var utcSeconds = moment.value().toFloat();
    var utcMinutes = (utcSeconds / 60.0) - 1440.0 * Math.floor((utcSeconds / 60.0) / 1440.0);
    var trueSolarTime = utcMinutes + eqTime + 4.0 * longitude;
    trueSolarTime = trueSolarTime - 1440.0 * Math.floor(trueSolarTime / 1440.0);

    var hourAngle = trueSolarTime / 4.0 - 180.0;
    if (hourAngle < -180.0) {
      hourAngle += 360.0;
    }

    var latRad = Math.toRadians(latitude);
    var decRad = Math.toRadians(declination);
    var haRad = Math.toRadians(hourAngle);

    var altitude = Math.toDegrees(Math.asin(Math.sin(latRad) * Math.sin(decRad) + Math.cos(latRad) * Math.cos(decRad) * Math.cos(haRad)));

    var maxAltitude = 90.0 - absFloat(latitude - declination);

    return {
      "altitude" => altitude,
      "maxAltitude" => maxAltitude,
      "declination" => declination,
      "hourAngle" => hourAngle
    };
  }

  static function calculateSunAzimuth(latitude as Float, declination as Float, hourAngle as Float) as Float {
    var latRad = Math.toRadians(latitude);
    var decRad = Math.toRadians(declination);
    var haRad = Math.toRadians(hourAngle);
    return hourAngleToAzimuth(haRad, latRad, decRad);
  }

  private static function normalizeDegrees(value as Float) as Float {
    var rotations = Math.floor(value / 360.0);
    var normalized = value - rotations * 360.0;
    if (normalized < 0) {
      normalized += 360.0;
    }
    return normalized;
  }

  private static function getAzimuthDirection(latitude as Float) as String {
    return (latitude >= 0) ? "clockwise" : "counterclockwise";
  }

  private static function calculateSunriseSunsetAzimuth(latitude as Float, declination as Float) as Lang.Dictionary {
    var latRad = Math.toRadians(latitude);
    var decRad = Math.toRadians(declination);
    var zenithRad = Math.toRadians(90.833);
    var cosH0 = (Math.cos(zenithRad) - Math.sin(latRad) * Math.sin(decRad)) / (Math.cos(latRad) * Math.cos(decRad));

    if (cosH0 > 1 || cosH0 < -1) {
      var az = calculateSunAzimuth(latitude, declination, 0.0);
      return {
        "sunrise" => az,
        "sunset" => az
      };
    }

    var hourAngle = Math.acos(cosH0);
    var hourAngleDegrees = Math.toDegrees(hourAngle);
    var sunriseAz = calculateSunAzimuth(latitude, declination, -hourAngleDegrees);
    var sunsetAz = calculateSunAzimuth(latitude, declination, hourAngleDegrees);

    return {
      "sunrise" => sunriseAz,
      "sunset" => sunsetAz
    };
  }

  private static function hourAngleToAzimuth(hourAngleRad as Float, latRad as Float, decRad as Float) as Float {
    var numerator = -Math.sin(hourAngleRad) * Math.cos(decRad);
    var denominator = Math.cos(latRad) * Math.sin(decRad) - Math.sin(latRad) * Math.cos(decRad) * Math.cos(hourAngleRad);
    var azimuth = Math.toDegrees(Math.atan2(numerator, denominator));
    if (azimuth < 0) {
      azimuth += 360;
    }
    return azimuth;
  }

  private static function absFloat(value as Float) as Float {
    return (value < 0) ? -value : value;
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
