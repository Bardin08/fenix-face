import Toybox.Lang;
import Toybox.Math;

//! Turns raw values into the text on the face. Knows nothing about the device.
module Format {
    const MISSING = "--";
    const MINUTES_PER_HOUR = 60;
    // Each one is the start of the full name, so it both matches the status and is what the face shows.
    const STATUSES = ["PROD", "MAINT", "PEAK", "UNPROD", "OVER", "DETRAIN", "RECOV", "STRAIN", "PAUSED"] as Array<String>;
    // Fixed English names: Gregorian's own names follow the watch language.
    const WEEKDAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"] as Array<String>;

    function number(value as Numeric?) as String {
        return value == null ? MISSING : value.toNumber().toString();
    }

    function hours(minutes as Numeric?) as String {
        if (minutes == null) {
            return MISSING;
        }
        var roundedUp = (minutes.toNumber() + MINUTES_PER_HOUR - 1) / MINUTES_PER_HOUR;
        return roundedUp.toString() + "h";
    }

    function degrees(celsius as Numeric?) as String {
        return celsius == null ? MISSING : Math.round(celsius).toNumber().toString() + "°";
    }

    function percent(value as Numeric?) as String {
        return value == null ? MISSING : value.toNumber().toString() + "%";
    }

    //! The short name, or null for a status the face does not know, such as one in another language.
    function status(value as String?) as String? {
        if (value == null) {
            return null;
        }
        var upper = value.toUpper();
        for (var i = 0; i < STATUSES.size(); i++) {
            if (upper.find(STATUSES[i]) == 0) {
                return STATUSES[i];
            }
        }
        return null;
    }

    function time(hour as Number, minute as Number) as String {
        return hour.format("%02d") + ":" + minute.format("%02d");
    }

    //! dayOfWeek counts from 1 for Sunday, as Gregorian.Info does.
    function date(dayOfWeek as Number, day as Number) as String {
        return WEEKDAYS[dayOfWeek - 1] + " " + day.toString();
    }
}
