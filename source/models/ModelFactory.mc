import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Lang;

class ModelFactory {

  static function buildModels() as AppModels? {
    var baseData = BaseDataFactory.buildBaseData();
    if (baseData == null) {
      return null;
    }

    var models = new AppModels();
    var compassModel = CompassModelFactory.buildFromBaseData(baseData, true);
    var yearModel = buildYearModel(baseData);
    compassModel.currentSeason = getCurrentSeason(yearModel);
    models.compassModel = compassModel;
    models.yearModel = yearModel;
    return models;
  }

  private static function getCurrentSeason(yearModel as YearModel) as SeasonModel.Season {
    var monthStarts = yearModel.monthStartDays;
    var seasons = yearModel.monthSeasons;
    var day = yearModel.currentDayOfYear;
    for (var idx = monthStarts.size() - 1; idx >= 0; idx--) {
      if (day >= monthStarts[idx]) {
        return seasons[idx];
      }
    }
    return seasons[0];
  }

  private static function buildYearModel(baseData as BaseData) as YearModel {
    var shortestDayDuration = null;
    var longestDayDuration = null;
    var shortestDayOfYear = baseData.currentDayOfYear;
    var longestDayOfYear = baseData.currentDayOfYear;

    var solsticeDayIndices = getSolsticeDayIndices(baseData.year);
    for (var idx = 0; idx < solsticeDayIndices.size(); idx++) {
      var dayIndex = solsticeDayIndices[idx];
      var dayMoment = baseData.startOfYear.add(new Time.Duration((dayIndex - 1) * Gregorian.SECONDS_PER_DAY));
      var daylightDuration = BaseDataFactory.calculateDaylightDurationForMoment(baseData.location, dayMoment);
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
      shortestDayDuration = baseData.currentDayDuration;
    }
    if (longestDayDuration == null) {
      longestDayDuration = baseData.currentDayDuration;
    }

    var yearModel = new YearModel();
    yearModel.shortestDayOfYear = shortestDayOfYear;
    yearModel.longestDayOfYear = longestDayOfYear;
    yearModel.currentDayOfYear = baseData.currentDayOfYear;
    yearModel.daysInYear = baseData.daysInYear;
    yearModel.shortestDayDuration = shortestDayDuration;
    yearModel.longestDayDuration = longestDayDuration;
    yearModel.currentDayDuration = baseData.currentDayDuration;
    yearModel.monthStartDays = getMonthStartDays(baseData.year);
    yearModel.dayLengthSamples = getDayLengthSamples(baseData.year, baseData.startOfYear, baseData.location);
    yearModel.monthSeasons = getMonthSeasons(baseData.year, baseData.startOfYear, baseData.location, yearModel.dayLengthSamples);
    return yearModel;
  }

  private static function getSolsticeDayIndices(year as Number) as Array<Number> {
    var days = [];
    var juneDays = [20, 21, 22];
    var decemberDays = [21, 22, 23];

    for (var idx = 0; idx < juneDays.size(); idx++) {
      days.add(BaseDataFactory.getDayOfYear(year, 6, juneDays[idx]));
    }
    for (var idx2 = 0; idx2 < decemberDays.size(); idx2++) {
      days.add(BaseDataFactory.getDayOfYear(year, 12, decemberDays[idx2]));
    }
    return days;
  }

  private static function getMonthStartDays(year as Number) as Array<Number> {
    var days = [];
    for (var month = 1; month <= 12; month++) {
      days.add(BaseDataFactory.getDayOfYear(year, month, 1));
    }
    return days;
  }

  private static function getDayLengthSamples(year as Number, startOfYear as Moment, here) as Array<DayLengthSample> {
    var samples = [] as Array<DayLengthSample>;
    for (var month = 1; month <= 12; month++) {
      addDayLengthSample(samples, startOfYear, here, BaseDataFactory.getDayOfYear(year, month, 1));
      addDayLengthSample(samples, startOfYear, here, BaseDataFactory.getDayOfYear(year, month, 15));
    }
    return samples;
  }

  private static function addDayLengthSample(samples as Array<DayLengthSample>, startOfYear as Moment, here, dayOfYear as Number) as Void {
    var sample = buildDayLengthSample(startOfYear, here, dayOfYear);
    if (sample != null) {
      samples.add(sample);
    }
  }

  private static function getMonthSeasons(year as Number, startOfYear as Moment, here, samples as Array<DayLengthSample>) as Array<SeasonModel.Season> {
    var seasons = [] as Array<SeasonModel.Season>;
    for (var month = 1; month <= 12; month++) {
      var midMonthDay = BaseDataFactory.getDayOfYear(year, month, 15);
      var sample = findSampleForDay(samples, midMonthDay);
      if (sample == null) {
        sample = buildDayLengthSample(startOfYear, here, midMonthDay);
      }
      var durationSeconds = (sample == null) ? 0 : sample.duration.value();
      var season = SeasonCalculator.determineSeason(durationSeconds);
      seasons.add(season);
    }
    return seasons;
  }

  private static function findSampleForDay(samples as Array<DayLengthSample>, dayOfYear as Number) as DayLengthSample? {
    for (var idx = 0; idx < samples.size(); idx++) {
      var sample = samples[idx];
      if (sample.day == dayOfYear) {
        return sample;
      }
    }
    return null;
  }

  private static function buildDayLengthSample(startOfYear as Moment, here, dayOfYear as Number) as DayLengthSample? {
    var dayMoment = startOfYear.add(new Time.Duration((dayOfYear - 1) * Gregorian.SECONDS_PER_DAY));
    var daylightDuration = BaseDataFactory.calculateDaylightDurationForMoment(here, dayMoment);
    if (daylightDuration == null) {
      return null;
    }
    return new DayLengthSample(dayOfYear, daylightDuration);
  }
}
