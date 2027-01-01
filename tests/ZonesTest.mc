import Toybox.Complications;
import Toybox.Lang;
import Toybox.Test;

(:debug)
const MORNING = 9;

(:test)
function zones_at_metricCentres_returnsTheMetric(logger as Test.Logger) as Boolean {
    Test.assert(Zones.at(152, 100, MORNING) == Complications.COMPLICATION_TYPE_SLEEP_SCORE);
    Test.assert(Zones.at(299, 100, MORNING) == Complications.COMPLICATION_TYPE_RECOVERY_TIME);
    Test.assert(Zones.at(84, 300, MORNING) == Complications.COMPLICATION_TYPE_HEART_RATE);
    Test.assert(Zones.at(227, 300, MORNING) == Complications.COMPLICATION_TYPE_STEPS);
    Test.assert(Zones.at(370, 300, MORNING) == Complications.COMPLICATION_TYPE_BODY_BATTERY);
    Test.assert(Zones.at(160, 370, MORNING) == Complications.COMPLICATION_TYPE_CALORIES);
    Test.assert(Zones.at(302, 370, MORNING) == Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
    Test.assert(Zones.at(227, 412, MORNING) == Complications.COMPLICATION_TYPE_BATTERY);
    return true;
}

(:test)
function zones_at_rowAndColumnEdges_belongToOneMetric(logger as Test.Logger) as Boolean {
    Test.assert(Zones.at(155, 300, MORNING) == Complications.COMPLICATION_TYPE_HEART_RATE);
    Test.assert(Zones.at(156, 300, MORNING) == Complications.COMPLICATION_TYPE_STEPS);
    Test.assert(Zones.at(298, 300, MORNING) == Complications.COMPLICATION_TYPE_STEPS);
    Test.assert(Zones.at(299, 300, MORNING) == Complications.COMPLICATION_TYPE_BODY_BATTERY);
    Test.assert(Zones.at(227, 343, MORNING) == Complications.COMPLICATION_TYPE_STEPS);
    Test.assert(Zones.at(227, 389, MORNING) == Complications.COMPLICATION_TYPE_CALORIES);
    Test.assert(Zones.at(227, 390, MORNING) == Complications.COMPLICATION_TYPE_BATTERY);
    return true;
}

(:test)
function zones_at_dateAndTime_returnsNull(logger as Test.Logger) as Boolean {
    Test.assert(Zones.at(227, 50, MORNING) == null);
    Test.assert(Zones.at(227, 190, MORNING) == null);
    return true;
}

(:test)
function zones_topLeft_changesAtFourAndNoon(logger as Test.Logger) as Boolean {
    Test.assert(Zones.topLeft(3) == Complications.COMPLICATION_TYPE_STRESS);
    Test.assert(Zones.topLeft(4) == Complications.COMPLICATION_TYPE_SLEEP_SCORE);
    Test.assert(Zones.topLeft(11) == Complications.COMPLICATION_TYPE_SLEEP_SCORE);
    Test.assert(Zones.topLeft(12) == Complications.COMPLICATION_TYPE_STRESS);
    Test.assert(Zones.at(152, 100, 12) == Complications.COMPLICATION_TYPE_STRESS);
    return true;
}
