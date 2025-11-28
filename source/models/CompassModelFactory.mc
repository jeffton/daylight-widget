import Toybox.Time;
import Toybox.Time.Gregorian;

(:glance)
class CompassModelFactory {

  static function buildModel() as CompassModel? {
    var baseData = CompassDataFactory.buildCompassData();
    if (baseData == null) {
      return null;
    }

    var model = CompassDataFactory.buildCompassModel(baseData);
    var midMonthDuration = getMidMonthDuration(baseData);
    model.currentSeason = SeasonCalculator.determineSeason(midMonthDuration.value());

    return model;
  }

  private static function getMidMonthDuration(baseData as BaseData) as Time.Duration {
    var today = Time.today();
    var dateInfo = Gregorian.info(today, Time.FORMAT_SHORT);
    var midMonthDayOfYear = CompassDataFactory.getDayOfYear(dateInfo.year, dateInfo.month, 15);
    var midMonthMoment = baseData.startOfYear.add(new Time.Duration((midMonthDayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var midMonthDuration = CompassDataFactory.calculateDaylightDurationForMoment(baseData.location, midMonthMoment);

    if (midMonthDuration == null) {
      return baseData.currentDayDuration;
    }

    return midMonthDuration;
  }
}
