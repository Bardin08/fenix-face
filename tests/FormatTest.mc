import Toybox.Lang;
import Toybox.Test;

(:test)
function number_missing_showsDashes(logger as Logger) as Boolean {
    Test.assertEqual(Format.number(null), "--");
    Test.assertEqual(Format.hours(null), "--");
    Test.assertEqual(Format.degrees(null), "--");
    Test.assertEqual(Format.percent(null), "--");
    return true;
}

(:test)
function hours_partialHour_roundsUp(logger as Logger) as Boolean {
    Test.assertEqual(Format.hours(0), "0h");
    Test.assertEqual(Format.hours(1), "1h");
    Test.assertEqual(Format.hours(60), "1h");
    Test.assertEqual(Format.hours(61), "2h");
    return true;
}

(:test)
function degrees_fraction_roundsToNearest(logger as Logger) as Boolean {
    Test.assertEqual(Format.degrees(-1.6f), "-2°");
    Test.assertEqual(Format.degrees(-0.4f), "0°");
    Test.assertEqual(Format.degrees(21.5f), "22°");
    return true;
}

(:test)
function percent_fraction_dropsIt(logger as Logger) as Boolean {
    Test.assertEqual(Format.percent(71.9f), "71%");
    return true;
}

(:test)
function time_singleDigits_padsWithZero(logger as Logger) as Boolean {
    Test.assertEqual(Format.time(9, 5), "09:05");
    Test.assertEqual(Format.time(0, 0), "00:00");
    return true;
}

(:test)
function date_weekEdges_usesEnglishNames(logger as Logger) as Boolean {
    Test.assertEqual(Format.date(1, 3), "SUN 3");
    Test.assertEqual(Format.date(7, 31), "SAT 31");
    return true;
}

(:test)
function status_knownName_isShortened(logger as Logger) as Boolean {
    Test.assertEqual(Format.status("Productive") as String, "PROD");
    Test.assertEqual(Format.status("UNPRODUCTIVE") as String, "UNPROD");
    Test.assertEqual(Format.status("Maintaining") as String, "MAINT");
    Test.assertEqual(Format.status("Recovery") as String, "RECOV");
    return true;
}

(:test)
function status_unknownName_isNull(logger as Logger) as Boolean {
    Test.assert(Format.status(null) == null);
    Test.assert(Format.status("") == null);
    Test.assert(Format.status("No Status") == null);
    Test.assert(Format.status("Формування") == null);
    return true;
}
