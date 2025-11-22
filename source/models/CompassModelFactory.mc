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
    if (previousDayDuration == null) {
      previousDayDuration = currentDayDuration;
    }

    var solarPosition = SolarCalculator.calculateSolarPosition(now, latitude, longitude);
    var declination = solarPosition["declination"].toFloat();
    var hourAngle = solarPosition["hourAngle"].toFloat();
    var sunTrack = SolarCalculator.calculateSunriseSunsetAzimuth(latitude, declination);
    var currentSunAzimuth = SolarCalculator.calculateSunAzimuth(latitude, declination, hourAngle).toNumber();

    var model = new CompassModel();
    model.currentDayDuration = currentDayDuration;
    model.currentDayLengthDisplay = DayLengthFormatter.formatDayLengthString(currentDayDuration);
    model.dayLengthChange = DayLengthFormatter.formatDayLengthChange(currentDayDuration, previousDayDuration);
    model.currentSunAzimuth = currentSunAzimuth;
    model.currentSolarAltitude = solarPosition["altitude"];
    model.minSunAzimuth = sunTrack["sunrise"];
    model.maxSunAzimuth = sunTrack["sunset"];
    model.azimuthDirection = getAzimuthDirection(latitude);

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

  private static function getAzimuthDirection(latitude as Float) as String {
    return (latitude >= 0) ? "clockwise" : "counterclockwise";
  }
}
