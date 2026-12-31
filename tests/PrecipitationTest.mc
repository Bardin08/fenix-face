import Toybox.Lang;
import Toybox.Test;
import Toybox.Time;
import Toybox.Weather;

(:debug)
module PrecipitationTest {
    const HOUR = 3600;
    const HOUR_START = 500000 * HOUR;
    const NOW = HOUR_START + 40 * 60;

    function hour(hoursFromCurrent as Number, chance as Number?) as Weather.HourlyForecast {
        var entry = new Weather.HourlyForecast();
        entry.forecastTime = new Time.Moment(HOUR_START + hoursFromCurrent * HOUR);
        entry.precipitationChance = chance;
        return entry;
    }

    function chanceOf(forecast as Array<Weather.HourlyForecast>?) as Number? {
        var worst = Precipitation.worstHour(forecast, NOW);
        return worst == null ? null : worst.precipitationChance;
    }
}

(:test)
function worstHour_severalWetHours_returnsTheHighestChance(logger as Test.Logger) as Boolean {
    Test.assert(PrecipitationTest.chanceOf([
        PrecipitationTest.hour(0, 60), PrecipitationTest.hour(1, 80), PrecipitationTest.hour(2, 70)
    ]) == 80);
    return true;
}

(:test)
function worstHour_threshold_countsFromFifty(logger as Test.Logger) as Boolean {
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(1, 50)]) == 50);
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(1, 49)]) == null);
    return true;
}

(:test)
function worstHour_window_isTheCurrentHourAndTheNextThree(logger as Test.Logger) as Boolean {
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(-1, 90)]) == null);
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(0, 90)]) == 90);
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(3, 90)]) == 90);
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(4, 90)]) == null);
    return true;
}

(:test)
function worstHour_missingData_returnsNull(logger as Test.Logger) as Boolean {
    Test.assert(PrecipitationTest.chanceOf(null) == null);
    Test.assert(PrecipitationTest.chanceOf([PrecipitationTest.hour(1, null), new Weather.HourlyForecast()]) == null);
    return true;
}

(:test)
function word_freezing_isSnow(logger as Test.Logger) as Boolean {
    Test.assertEqual(Precipitation.word(0), "SNOW");
    Test.assertEqual(Precipitation.word(0.5f), "RAIN");
    Test.assertEqual(Precipitation.word(null), "RAIN");
    return true;
}
