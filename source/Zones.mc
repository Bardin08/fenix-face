import Toybox.Complications;
import Toybox.Lang;

//! Which metric owns a point on the screen. Follows the layout in FaceView.
module Zones {
    const TOP_ROW_START = 72;
    const TIME_START = 136;
    const MAIN_ROW_START = 256;
    const BOTTOM_ROW_START = 344;
    const BATTERY_START = 390;

    const SLEEP_FROM_HOUR = 4;
    const STRESS_FROM_HOUR = 12;

    const HALF_X = 228;
    const STEPS_START_X = 156;
    const BODY_START_X = 299;

    //! The metric at the left of the top row at this hour of the day.
    function topLeft(hour as Number) as Complications.Type {
        return hour >= SLEEP_FROM_HOUR && hour < STRESS_FROM_HOUR
            ? Complications.COMPLICATION_TYPE_SLEEP_SCORE
            : Complications.COMPLICATION_TYPE_STRESS;
    }

    //! The metric at the right of the top row: training status once recovery is over.
    function topRight(recoveryMinutes as Numeric?, trainingStatus as String?) as Complications.Type {
        return recoveryMinutes != null && recoveryMinutes <= 0 && trainingStatus != null
            ? Complications.COMPLICATION_TYPE_TRAINING_STATUS
            : Complications.COMPLICATION_TYPE_RECOVERY_TIME;
    }

    //! Null for the date and the time, which open nothing.
    function at(x as Number, y as Number, hour as Number, topRight as Complications.Type) as Complications.Type? {
        if (y >= BATTERY_START) {
            return Complications.COMPLICATION_TYPE_BATTERY;
        }
        if (y >= BOTTOM_ROW_START) {
            return x < HALF_X ? Complications.COMPLICATION_TYPE_CALORIES : Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE;
        }
        if (y >= MAIN_ROW_START) {
            if (x < STEPS_START_X) {
                return Complications.COMPLICATION_TYPE_HEART_RATE;
            }
            return x < BODY_START_X ? Complications.COMPLICATION_TYPE_STEPS : Complications.COMPLICATION_TYPE_BODY_BATTERY;
        }
        if (y >= TOP_ROW_START && y < TIME_START) {
            return x < HALF_X ? topLeft(hour) : topRight;
        }
        return null;
    }
}
