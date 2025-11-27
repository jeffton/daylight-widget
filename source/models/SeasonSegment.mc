import Toybox.Lang;

class SeasonSegment {
  var season as SeasonModel.Season;
  var start as Number;
  var end as Number;

  function initialize(season as SeasonModel.Season, start as Number, end as Number) {
    self.season = season;
    self.start = start;
    self.end = end;
  }
}
