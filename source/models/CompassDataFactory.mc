import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Lang;

(:glance)
class CompassDataFactory {

  static function buildCompassData() as BaseData? {
    var today = Time.today();
    var now = Time.now();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var year = dateInfo.year;
    var currentDayOfYear = getDayOfYear(year, dateInfo.month, dateInfo.day);
    var daysInYear = isLeapYear(year) ? 366 : 365;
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

    var currentDayDuration = calculateDaylightDurationForMoment(here, today);
    if (currentDayDuration == null) {
      return null;
    }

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
    var azimuthDirection = getAzimuthDirection(latitude);

    var baseData = new BaseData();
    baseData.year = year;
    baseData.location = here;
    baseData.latitude = latitude;
    baseData.currentDayOfYear = currentDayOfYear;
    baseData.daysInYear = daysInYear;
    baseData.startOfYear = startOfYear;
    baseData.currentDayDuration = currentDayDuration;
    baseData.previousDayDuration = previousDayDuration;
    baseData.sunTrack = sunTrack;
    baseData.currentSunAzimuth = currentSunAzimuth;
    baseData.isAzimuthClockwise = azimuthDirection;
    baseData.solarPosition = solarPosition;

    return baseData;
  }

  static function buildCompassModel(baseData as BaseData) as CompassModel {
    var compassModel = new CompassModel();
    var currentDayDuration = baseData.currentDayDuration;
    var previousDayDuration = baseData.previousDayDuration;
    compassModel.currentDayDuration = currentDayDuration;
    compassModel.currentDayLengthDisplay = DayLengthFormatter.formatDayLengthString(currentDayDuration);
    compassModel.dayLengthChange = DayLengthFormatter.formatDayLengthChange(currentDayDuration, previousDayDuration);
    compassModel.minSunAzimuth = baseData.sunTrack.sunrise;
    compassModel.maxSunAzimuth = baseData.sunTrack.sunset;
    compassModel.currentSunAzimuth = baseData.currentSunAzimuth;
    compassModel.isAzimuthClockwise = baseData.isAzimuthClockwise;
    compassModel.currentSolarAltitude = baseData.solarPosition.altitude;
    return compassModel;
  }

  static function getDayOfYear(year as Number, month as Number, day as Number) as Number {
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

  static function calculateDaylightDurationForMoment(here, moment as Moment) as Time.Duration? {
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
