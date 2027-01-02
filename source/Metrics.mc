import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Time;
import Toybox.Weather;

//! Latest value of each metric, or null when the watch has none.
class Metrics {
    private const SUBSCRIBED = [
        Complications.COMPLICATION_TYPE_HEART_RATE,
        Complications.COMPLICATION_TYPE_BODY_BATTERY,
        Complications.COMPLICATION_TYPE_SLEEP_SCORE,
        Complications.COMPLICATION_TYPE_STRESS,
        Complications.COMPLICATION_TYPE_RECOVERY_TIME,
        Complications.COMPLICATION_TYPE_TRAINING_STATUS,
        Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE,
        Complications.COMPLICATION_TYPE_BATTERY
    ] as Array<Complications.Type>;

    private var _values as Dictionary<Complications.Type, Numeric> = {} as Dictionary<Complications.Type, Numeric>;

    private var _trainingStatus as String? = null;

    private var _wetHour as Weather.HourlyForecast? = null;
    private var _wetHourMinute as Number = -1;

    function initialize() {
        Complications.registerComplicationChangeCallback(method(:onChanged));
        for (var i = 0; i < SUBSCRIBED.size(); i++) {
            subscribe(SUBSCRIBED[i]);
        }
    }

    function get(type as Complications.Type) as Numeric? {
        return _values[type];
    }

    //! Short name, or null when the watch has none or the face does not know it.
    function trainingStatus() as String? {
        return _trainingStatus;
    }

    function topRight() as Complications.Type {
        return Zones.topRight(get(Complications.COMPLICATION_TYPE_RECOVERY_TIME), _trainingStatus);
    }

    function steps() as Number? {
        return ActivityMonitor.getInfo().steps;
    }

    function calories() as Number? {
        return ActivityMonitor.getInfo().calories;
    }

    //! The hour to warn about, or null. Read once a minute: the active face redraws every second.
    function wetHour() as Weather.HourlyForecast? {
        var now = Time.now().value();
        var minute = now / Time.Gregorian.SECONDS_PER_MINUTE;
        if (minute != _wetHourMinute) {
            _wetHourMinute = minute;
            _wetHour = Precipitation.worstHour(Weather.getHourlyForecast(), now);
        }
        return _wetHour;
    }

    function onChanged(id as Complications.Id) as Void {
        read(id);
    }

    //! A metric the watch refuses stays null, so the rest of the face still draws.
    private function subscribe(type as Complications.Type) as Void {
        try {
            var id = new Complications.Id(type);
            Complications.subscribeToUpdates(id);
            read(id);
        } catch (e) {
            _values.remove(type);
        }
    }

    private function read(id as Complications.Id) as Void {
        var type = id.getType();
        try {
            var value = Complications.getComplication(id).value;
            if (type == Complications.COMPLICATION_TYPE_TRAINING_STATUS) {
                _trainingStatus = value instanceof String ? Format.status(value) : null;
            } else if (value instanceof Number || value instanceof Float) {
                _values[type] = value;
            } else {
                _values.remove(type);
            }
        } catch (e) {
            _values.remove(type);
        }
    }
}
