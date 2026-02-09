import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Math;
import Toybox.Lang;

(:glance)
class DayLengthFormatter {

  static function formatDayLengthChange(currentDuration as Time.Duration, previousDuration as Time.Duration?) as String {
    if (previousDuration == null) {
      return "0 m 00";
    }

    var comparison = currentDuration.compare(previousDuration);
    if (comparison == 0) {
      return "0 m 00";
    }
    var sign = (comparison > 0) ? "+ " : "- ";
    var magnitudeSeconds = currentDuration.subtract(previousDuration).value();
    var roundedSeconds = Math.round(magnitudeSeconds).toNumber();
    var minutes = roundedSeconds / 60;
    var seconds = roundedSeconds % 60;
    if (seconds == 60) {
      seconds = 0;
      minutes += 1;
    }
    var secondStr = seconds.toString();
    if (seconds < 10) {
      secondStr = "0" + secondStr;
    }
    return sign + minutes.toString() + " m " + secondStr;
  }

  static function formatDayLengthString(duration as Time.Duration) as String {
    var totalSeconds = duration.value();
    var hours = Math.floor(totalSeconds / 3600.0).toNumber();
    var remainingSeconds = totalSeconds - hours * 3600.0;
    var minutes = Math.round(remainingSeconds / 60.0).toNumber();
    if (minutes == 60) {
      hours += 1;
      minutes = 0;
    }
    var minuteStr = minutes.toString();
    if (minutes < 10) {
      minuteStr = "0" + minuteStr;
    }
    return hours.toString() + " h " + minuteStr;
  }

  static function formatClockTime(moment as Moment) as String {
    var info = Gregorian.info(moment, Time.FORMAT_SHORT);
    var hourStr = info.hour.toString();
    var minuteStr = info.min.toString();
    if (info.min < 10) {
      minuteStr = "0" + minuteStr;
    }
    return hourStr + ":" + minuteStr;
  }
}
