import Toybox.Lang;

(:glance)
class Model {

  var shortestDayOfYear as Number;
  var longestDayOfYear as Number;
  var currentDayOfYear as Number;
  var daysInYear as Number;

  var shortestDayMinutes as Number;
  var longestDayMinutes as Number;
  var currentDayMinutes as Number;
  var monthStartDays as Array<Number>;
  var dayLengthSamples as Array<Lang.Dictionary>;
  
  function initialize(shortestDayOfYear as Number, 
                      longestDayOfYear as Number, 
                      currentDayOfYear as Number, 
                      daysInYear as Number,
                      shortestDayMinutes as Number,
                      longestDayMinutes as Number,
                      currentDayMinutes as Number,
                      monthStartDays as Array<Number>,
                      dayLengthSamples as Array<Lang.Dictionary>) {
    self.shortestDayOfYear = shortestDayOfYear;
    self.longestDayOfYear = longestDayOfYear;
    self.currentDayOfYear = currentDayOfYear;
    self.daysInYear = daysInYear;
    self.shortestDayMinutes = shortestDayMinutes;
    self.longestDayMinutes = longestDayMinutes;
    self.currentDayMinutes = currentDayMinutes;
    self.monthStartDays = monthStartDays;
    self.dayLengthSamples = dayLengthSamples;
  }
  
}
