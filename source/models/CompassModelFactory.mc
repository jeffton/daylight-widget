import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Lang;

(:glance)
class CompassModelFactory {

  static function buildModel() as CompassModel? {
    var today = Time.today();
    var now = Time.now();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var secondsFromYearStart = (currentDayOfYear - 1) * Gregorian.SECONDS_PER_DAY;
    var startOfYear = today.subtract(new Time.Duration(secondsFromYearStart));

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
    var midMonthDayOfYear = getDayOfYear(year, dateInfo.month, 15);
    var midMonthMoment = startOfYear.add(new Time.Duration((midMonthDayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var midMonthDuration = currentDayDuration;

    var yesterdayMoment = today.subtract(new Time.Duration(Gregorian.SECONDS_PER_DAY));
    var previousDayDuration = calculateDaylightDurationForMoment(here, yesterdayMoment);
    if (previousDayDuration == null) {
      previousDayDuration = currentDayDuration;
    }

    var solarPosition = SolarCalculator.calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition.declination;
    var hourAngle = solarPosition.hourAngle;
    var sunTrack = SolarCalculator.calculateSunriseSunsetAzimuth(latitude, declination);
    var currentSunAzimuth = SolarCalculator.calculateSunAzimuth(latitude, declination, hourAngle);
    var calculatedMidMonthDuration = calculateDaylightDurationForMoment(here, midMonthMoment);
    if (calculatedMidMonthDuration != null) {
      midMonthDuration = calculatedMidMonthDuration;
    }

    var model = new CompassModel();
    model.currentDayDuration = currentDayDuration;
    model.currentDayLengthDisplay = DayLengthFormatter.formatDayLengthString(currentDayDuration);
    model.dayLengthChange = DayLengthFormatter.formatDayLengthChange(currentDayDuration, previousDayDuration);
    model.currentSunAzimuth = currentSunAzimuth;
    model.currentSolarAltitude = solarPosition.altitude;
    model.minSunAzimuth = sunTrack.sunrise;
    model.maxSunAzimuth = sunTrack.sunset;
    model.isAzimuthClockwise = getAzimuthDirection(latitude);
    model.currentSeason = SeasonCalculator.determineSeason(midMonthDuration.value());

    return model;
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

  private static function getAzimuthDirection(latitude as Float) as Boolean {
    return latitude >= 0;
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
