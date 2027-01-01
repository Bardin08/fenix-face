import Toybox.Lang;
import Toybox.Weather;

//! Picks the hour of the forecast worth warning about. Knows nothing about the device.
module Precipitation {
    const MIN_CHANCE = 50;
    const HOURS_AHEAD = 3;
    const SECONDS_PER_HOUR = 3600;
    const FREEZING = 0;

    //! The likeliest wet hour among the current one and the next three, or null when none is likely.
    //! now is in seconds since the epoch.
    function worstHour(forecast as Array<Weather.HourlyForecast>?, now as Number) as Weather.HourlyForecast? {
        if (forecast == null) {
            return null;
        }
        var worst = null;
        var highest = MIN_CHANCE - 1;
        for (var i = 0; i < forecast.size(); i++) {
            var time = forecast[i].forecastTime;
            var chance = forecast[i].precipitationChance;
            if (time == null || chance == null) {
                continue;
            }
            var secondsAhead = time.value() - now;
            if (secondsAhead > -SECONDS_PER_HOUR && secondsAhead <= HOURS_AHEAD * SECONDS_PER_HOUR && chance > highest) {
                worst = forecast[i];
                highest = chance;
            }
        }
        return worst;
    }

    function word(celsius as Numeric?) as String {
        return celsius != null && celsius <= FREEZING ? "SNOW" : "RAIN";
    }
}
