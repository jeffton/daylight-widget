import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

(:glance)
class CompassModelFactory {

  static function buildModel() as CompassModel? {
    var baseData = BaseDataFactory.buildBaseData();
    if (baseData == null) {
      return null;
    }

    var model = buildFromBaseData(baseData, false);
    var midMonthDuration = getMidMonthDuration(baseData);
    model.currentSeason = SeasonCalculator.determineSeason(midMonthDuration.value());

    return model;
  }

  static function buildFromBaseData(baseData as BaseData, includeSunEvents as Boolean) as CompassModel {
    var compassModel = new CompassModel();
    var currentDayDuration = baseData.currentDayDuration;
    var previousDayDuration = baseData.previousDayDuration;
    compassModel.currentDayDuration = currentDayDuration;
    compassModel.currentDayLengthDisplay = DayLengthFormatter.formatDayLengthString(currentDayDuration);
    compassModel.dayLengthChange = DayLengthFormatter.formatDayLengthChange(currentDayDuration, previousDayDuration);

    if (includeSunEvents) {
      var today = Time.today();
      var sunrise = Weather.getSunrise(baseData.location, today);
      var sunset = Weather.getSunset(baseData.location, today);
      if (sunrise != null) {
        compassModel.sunriseDisplay = DayLengthFormatter.formatClockTime(sunrise);
      }
      if (sunset != null) {
        compassModel.sunsetDisplay = DayLengthFormatter.formatClockTime(sunset);
      }
    }

    compassModel.minSunAzimuth = baseData.sunTrack.sunrise;
    compassModel.maxSunAzimuth = baseData.sunTrack.sunset;
    compassModel.currentSunAzimuth = baseData.currentSunAzimuth;
    compassModel.isAzimuthClockwise = baseData.isAzimuthClockwise;
    compassModel.currentSolarAltitude = baseData.solarPosition.altitude;
    return compassModel;
  }

  private static function getMidMonthDuration(baseData as BaseData) as Time.Duration {
    var today = Time.today();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var midMonthDayOfYear = BaseDataFactory.getDayOfYear(dateInfo.year, dateInfo.month, 15);
    var midMonthMoment = baseData.startOfYear.add(new Time.Duration((midMonthDayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var midMonthDuration = BaseDataFactory.calculateDaylightDurationForMoment(baseData.location, midMonthMoment);

    return midMonthDuration;
  }
}
