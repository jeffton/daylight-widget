import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;
import Toybox.Time;

(:test)
function testConeSweepClockwiseAndCounterClockwise(logger as Test.Logger) as Boolean {
  var winter = new CompassModel();
  winter.minSunAzimuth = 133.0f;
  winter.maxSunAzimuth = 227.0f;
  winter.isAzimuthClockwise = true;
  Test.assert((SolarDial.coneSweepDegrees(winter) - 94.0f).abs() < 0.01f);

  var summer = new CompassModel();
  summer.minSunAzimuth = 44.0f;
  summer.maxSunAzimuth = 316.0f;
  summer.isAzimuthClockwise = true;
  Test.assert((SolarDial.coneSweepDegrees(summer) - 272.0f).abs() < 0.01f);

  var wrap = new CompassModel();
  wrap.minSunAzimuth = 350.0f;
  wrap.maxSunAzimuth = 10.0f;
  wrap.isAzimuthClockwise = true;
  Test.assert((SolarDial.coneSweepDegrees(wrap) - 20.0f).abs() < 0.01f);

  var south = new CompassModel();
  south.minSunAzimuth = 65.0f;
  south.maxSunAzimuth = 295.0f;
  south.isAzimuthClockwise = false;
  Test.assert((SolarDial.coneSweepDegrees(south) - 130.0f).abs() < 0.01f);

  var equal = new CompassModel();
  equal.minSunAzimuth = 180.0f;
  equal.maxSunAzimuth = 180.0f;
  equal.isAzimuthClockwise = true;
  Test.assertEqual(0.0f, SolarDial.coneSweepDegrees(equal));
  return true;
}

(:test)
function testConePolygonBoundsAndCenterVertex(logger as Test.Logger) as Boolean {
  var nearFull = new CompassModel();
  nearFull.minSunAzimuth = 1.0f;
  nearFull.maxSunAzimuth = 359.0f;
  nearFull.isAzimuthClockwise = true;

  var pts = SolarDial.buildConePolygon(nearFull, 124, 184, 83, 0.0f);
  Test.assert(pts.size() >= 3);
  Test.assert(pts.size() <= 64);
  Test.assertEqual(124, pts[0][0]);
  Test.assertEqual(184, pts[0][1]);

  var narrow = new CompassModel();
  narrow.minSunAzimuth = 175.0f;
  narrow.maxSunAzimuth = 185.0f;
  narrow.isAzimuthClockwise = true;
  var narrowPts = SolarDial.buildConePolygon(narrow, 124, 184, 83, 0.0f);
  Test.assert(narrowPts.size() >= 3);
  Test.assert(narrowPts.size() <= 64);
  Test.assertEqual(124, narrowPts[0][0]);
  Test.assertEqual(184, narrowPts[0][1]);

  var polar = new CompassModel();
  polar.minSunAzimuth = 180.0f;
  polar.maxSunAzimuth = 180.0f;
  polar.isAzimuthClockwise = true;
  Test.assertEqual(0, SolarDial.buildConePolygon(polar, 124, 184, 83, 0.0f).size());
  return true;
}

(:test)
function testSubDegreeSweepDoesNotCollapseIntoPolarBranch(logger as Test.Logger) as Boolean {
  var tinyCw = new CompassModel();
  tinyCw.minSunAzimuth = 179.8f;
  tinyCw.maxSunAzimuth = 180.2f;
  tinyCw.isAzimuthClockwise = true;
  var tinyCwSweep = SolarDial.coneSweepDegrees(tinyCw);
  Test.assert(tinyCwSweep > 0.3f && tinyCwSweep < 0.5f);
  Test.assert(SolarDial.buildConePolygon(tinyCw, 124, 184, 83, 0.0f).size() >= 3);
  var tinyCwArc = SolarDial.arcAnglesForSweep(tinyCw, 0.0f, tinyCwSweep);
  Test.assertEqual(270, tinyCwArc[0]);
  Test.assertEqual(269, tinyCwArc[1]);

  var nearlyFullCw = new CompassModel();
  nearlyFullCw.minSunAzimuth = 180.2f;
  nearlyFullCw.maxSunAzimuth = 179.8f;
  nearlyFullCw.isAzimuthClockwise = true;
  var nearlyFullCwSweep = SolarDial.coneSweepDegrees(nearlyFullCw);
  Test.assert(nearlyFullCwSweep > 359.5f && nearlyFullCwSweep < 359.7f);
  var nearlyFullPts = SolarDial.buildConePolygon(nearlyFullCw, 124, 184, 83, 0.0f);
  Test.assertEqual(62, nearlyFullPts.size());
  var nearlyFullCwArc = SolarDial.arcAnglesForSweep(nearlyFullCw, 0.0f, nearlyFullCwSweep);
  Test.assertEqual(270, nearlyFullCwArc[0]);
  Test.assertEqual(271, nearlyFullCwArc[1]);

  var tinyCcw = new CompassModel();
  tinyCcw.minSunAzimuth = 180.2f;
  tinyCcw.maxSunAzimuth = 179.8f;
  tinyCcw.isAzimuthClockwise = false;
  var tinyCcwSweep = SolarDial.coneSweepDegrees(tinyCcw);
  Test.assert(tinyCcwSweep > 0.3f && tinyCcwSweep < 0.5f);
  var tinyCcwArc = SolarDial.arcAnglesForSweep(tinyCcw, 0.0f, tinyCcwSweep);
  Test.assertEqual(270, tinyCcwArc[0]);
  Test.assertEqual(271, tinyCcwArc[1]);

  var nearlyFullCcw = new CompassModel();
  nearlyFullCcw.minSunAzimuth = 179.8f;
  nearlyFullCcw.maxSunAzimuth = 180.2f;
  nearlyFullCcw.isAzimuthClockwise = false;
  var nearlyFullCcwSweep = SolarDial.coneSweepDegrees(nearlyFullCcw);
  Test.assert(nearlyFullCcwSweep > 359.5f && nearlyFullCcwSweep < 359.7f);
  var nearlyFullCcwArc = SolarDial.arcAnglesForSweep(nearlyFullCcw, 0.0f, nearlyFullCcwSweep);
  Test.assertEqual(270, nearlyFullCcwArc[0]);
  Test.assertEqual(269, nearlyFullCcwArc[1]);
  return true;
}

(:test)
function testSolarDialDrawCoversAllModes(logger as Test.Logger) as Boolean {
  var buf = Graphics.createBufferedBitmap({:width => 390, :height => 390}).get() as BufferedBitmap;
  var dc = buf.getDc();
  dc.setAntiAlias(true);

  var winter = new CompassModel();
  winter.minSunAzimuth = 133.0f;
  winter.maxSunAzimuth = 227.0f;
  winter.currentSunAzimuth = 155.0f;
  winter.currentSolarAltitude = 6.0f;
  winter.currentDayDuration = new Time.Duration(25440);
  winter.isAzimuthClockwise = true;
  SolarDial.draw(dc, winter, 124, 184, 90, 0.0f, false);
  SolarDial.draw(dc, winter, 54, 50, 29, 0.0f, true);

  var tiny = new CompassModel();
  tiny.minSunAzimuth = 179.8f;
  tiny.maxSunAzimuth = 180.2f;
  tiny.currentSunAzimuth = 180.0f;
  tiny.currentSolarAltitude = 0.2f;
  tiny.currentDayDuration = new Time.Duration(600);
  tiny.isAzimuthClockwise = true;
  SolarDial.draw(dc, tiny, 124, 184, 90, 0.0f, false);
  SolarDial.draw(dc, tiny, 54, 50, 29, 0.0f, true);

  var polarDay = new CompassModel();
  polarDay.minSunAzimuth = 0.0f;
  polarDay.maxSunAzimuth = 0.0f;
  polarDay.currentSunAzimuth = 180.0f;
  polarDay.currentSolarAltitude = 14.0f;
  polarDay.currentDayDuration = new Time.Duration(86400);
  polarDay.isAzimuthClockwise = true;
  SolarDial.draw(dc, polarDay, 124, 184, 90, 0.0f, false);
  SolarDial.draw(dc, polarDay, 54, 50, 29, 0.0f, true);

  var polarNight = new CompassModel();
  polarNight.minSunAzimuth = 180.0f;
  polarNight.maxSunAzimuth = 180.0f;
  polarNight.currentSunAzimuth = 180.0f;
  polarNight.currentSolarAltitude = -8.0f;
  polarNight.currentDayDuration = new Time.Duration(0);
  polarNight.isAzimuthClockwise = true;
  SolarDial.draw(dc, polarNight, 124, 184, 90, 0.0f, false);

  return true;
}
