import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Position;
import Toybox.Weather;
import Toybox.Lang;

class ModelFactory {

  static function buildModels() as AppModels? {
    var baseData = buildBaseData();
    if (baseData == null) {
      return null;
    }

    var models = new AppModels();
    models.compassModel = buildCompassModel(baseData);
    models.yearModel = buildYearModel(baseData);
    return models;
  }

  private static function buildBaseData() as BaseData? {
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
    if (previousDayDuration == null) {
      previousDayDuration = currentDayDuration;
    }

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

    var baseData = new BaseData();
    baseData.year = year;
    baseData.location = here;
    baseData.latitude = latitude;
    baseData.currentDayOfYear = currentDayOfYear;
    baseData.daysInYear = daysInYear;
    baseData.startOfYear = startOfYear;
    baseData.currentDayDuration = currentDayDuration;
    baseData.previousDayDuration = previousDayDuration;
    baseData.shortestDayDuration = shortestDayDuration;
    baseData.longestDayDuration = longestDayDuration;
    baseData.shortestDayOfYear = shortestDayOfYear;
    baseData.longestDayOfYear = longestDayOfYear;
    baseData.sunTrack = sunTrack;
    baseData.currentSunAzimuth = currentSunAzimuth;
    baseData.azimuthDirection = azimuthDirection;
    baseData.solarPosition = solarPosition;

    return baseData;
  }

  private static function buildCompassModel(baseData as BaseData) as CompassModel {
    var compassModel = new CompassModel();
    var currentDayDuration = baseData.currentDayDuration;
    var previousDayDuration = baseData.previousDayDuration;
    compassModel.currentDayDuration = currentDayDuration;
    compassModel.currentDayLengthDisplay = DayLengthFormatter.formatDayLengthString(currentDayDuration);
    compassModel.dayLengthChange = DayLengthFormatter.formatDayLengthChange(currentDayDuration, previousDayDuration);
    compassModel.minSunAzimuth = baseData.sunTrack["sunrise"];
    compassModel.maxSunAzimuth = baseData.sunTrack["sunset"];
    compassModel.currentSunAzimuth = baseData.currentSunAzimuth;
    compassModel.azimuthDirection = baseData.azimuthDirection;
    compassModel.currentSolarAltitude = baseData.solarPosition["altitude"];
    return compassModel;
  }

  private static function buildYearModel(baseData as BaseData) as YearModel {
    var yearModel = new YearModel();
    yearModel.shortestDayOfYear = baseData.shortestDayOfYear;
    yearModel.longestDayOfYear = baseData.longestDayOfYear;
    yearModel.currentDayOfYear = baseData.currentDayOfYear;
    yearModel.daysInYear = baseData.daysInYear;
    yearModel.shortestDayDuration = baseData.shortestDayDuration;
    yearModel.longestDayDuration = baseData.longestDayDuration;
    yearModel.currentDayDuration = baseData.currentDayDuration;
    yearModel.monthStartDays = getMonthStartDays(baseData.year);
    yearModel.dayLengthSamples = getDayLengthSamples(baseData.startOfYear, baseData.location, baseData.daysInYear);
    return yearModel;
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
