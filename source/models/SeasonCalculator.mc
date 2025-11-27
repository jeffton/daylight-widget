import Toybox.Lang;

(:glance)
class SeasonCalculator {

  private static const BEACH_SEASON_THRESHOLD_SECONDS as Number = 39600; // 11 hours

  static function determineSeason(durationSeconds as Number) as SeasonModel.Season {
    if (durationSeconds >= SeasonCalculator.BEACH_SEASON_THRESHOLD_SECONDS) {
      return SeasonModel.BEACH;
    }
    return SeasonModel.ZEN;
  }
}
