import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;
import Toybox.Weather;

class FaceView extends WatchUi.WatchFace {
    private const WHITE = 0xFFFFFF;
    private const LIGHT_GREY = 0xCCCCCC;
    private const MID_GREY = 0x999999;
    private const ALWAYS_ON_GREY = 0x777777;

    private const CENTER_X = 227;
    private const TIME_Y = 236;
    private const MAIN_Y = 306;
    private const MAIN_LABEL_Y = 329;
    private const DATE_Y = 60;
    private const TOP_ROW_Y = 108;
    private const BOTTOM_ROW_Y = 377;
    private const BATTERY_Y = 418;
    private const WEATHER_X = 302;
    private const LABEL_GAP = 7;

    // Always-on time moves to the next offset each minute. The steps are wider than a digit stroke,
    // so no pixel stays lit for more than two minutes.
    private const SHIFTS = [[-20, -50], [20, 50], [-20, 50], [20, -50]] as Array<Array<Number>>;

    private var _metrics as Metrics;
    private var _time as FontResource;
    private var _main as FontResource;
    private var _quiet as FontResource;
    private var _label as FontResource;

    function initialize(metrics as Metrics) {
        WatchFace.initialize();
        _metrics = metrics;
        _time = WatchUi.loadResource(Rez.Fonts.Time) as FontResource;
        _main = WatchUi.loadResource(Rez.Fonts.Main) as FontResource;
        _quiet = WatchUi.loadResource(Rez.Fonts.Quiet) as FontResource;
        _label = WatchUi.loadResource(Rez.Fonts.Label) as FontResource;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        if (System.getDisplayMode() == System.DISPLAY_MODE_HIGH_POWER) {
            drawActive(dc);
        } else {
            drawAlwaysOn(dc);
        }
    }

    private function drawActive(dc as Dc) as Void {
        var clock = System.getClockTime();
        var today = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);

        text(dc, CENTER_X, TIME_Y, _time, WHITE, Format.time(clock.hour, clock.min));
        text(dc, CENTER_X, DATE_Y, _quiet, LIGHT_GREY, Format.date(today.day_of_week as Number, today.day as Number));

        mainMetric(dc, 84, "HR", Format.number(_metrics.get(Complications.COMPLICATION_TYPE_HEART_RATE)));
        mainMetric(dc, CENTER_X, "STEPS", Format.number(_metrics.steps()));
        mainMetric(dc, 370, "BODY", Format.number(_metrics.get(Complications.COMPLICATION_TYPE_BODY_BATTERY)));

        var topLeft = Zones.topLeft(clock.hour);
        var topLeftLabel = topLeft == Complications.COMPLICATION_TYPE_SLEEP_SCORE ? "SLEEP" : "STRESS";
        var status = _metrics.trainingStatus();
        var showsStatus = status != null && _metrics.topRight() == Complications.COMPLICATION_TYPE_TRAINING_STATUS;
        quietMetric(dc, 152, TOP_ROW_Y, topLeftLabel, Format.number(_metrics.get(topLeft)));
        if (showsStatus) {
            // Further right than recovery, so that "UNPROD" clears "STRESS 100".
            quietMetric(dc, 306, TOP_ROW_Y, "TRAIN", status as String);
        } else {
            quietMetric(dc, 299, TOP_ROW_Y, "RECOV", Format.hours(_metrics.get(Complications.COMPLICATION_TYPE_RECOVERY_TIME)));
        }
        var wetHour = _metrics.wetHour();
        // The row moves left to make room for the chance of rain at its widest, "-18° SNOW 100%".
        quietMetric(dc, wetHour == null ? 160 : 140, BOTTOM_ROW_Y, "KCAL", Format.number(_metrics.calories()));
        weather(dc, Format.degrees(_metrics.get(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE)), wetHour);
        quietMetric(dc, CENTER_X, BATTERY_Y, "BATT", Format.percent(_metrics.get(Complications.COMPLICATION_TYPE_BATTERY)));
    }

    private function drawAlwaysOn(dc as Dc) as Void {
        var clock = System.getClockTime();
        var shift = SHIFTS[clock.min % SHIFTS.size()];
        text(dc, CENTER_X + shift[0], TIME_Y + shift[1], _time, ALWAYS_ON_GREY, Format.time(clock.hour, clock.min));
    }

    private function mainMetric(dc as Dc, x as Number, label as String, value as String) as Void {
        text(dc, x, MAIN_Y, _main, WHITE, value);
        text(dc, x, MAIN_LABEL_Y, _label, MID_GREY, label);
    }

    //! The temperature, with the chance of rain or snow after it when one is close.
    private function weather(dc as Dc, temperature as String, wetHour as Weather.HourlyForecast?) as Void {
        if (wetHour == null) {
            quietMetric(dc, WEATHER_X, BOTTOM_ROW_Y, "TEMP", temperature);
            return;
        }
        var word = Precipitation.word(wetHour.temperature);
        var chance = Format.percent(wetHour.precipitationChance);
        var temperatureWidth = dc.getTextWidthInPixels(temperature, _quiet) + LABEL_GAP;
        var left = WEATHER_X - (temperatureWidth + pairWidth(dc, word, chance)) / 2;
        dc.setColor(LIGHT_GREY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, BOTTOM_ROW_Y - Graphics.getFontAscent(_quiet), _quiet, temperature, Graphics.TEXT_JUSTIFY_LEFT);
        pair(dc, left + temperatureWidth, BOTTOM_ROW_Y, word, chance, WHITE);
    }

    //! Label and value on one baseline, centred on x as a pair.
    private function quietMetric(dc as Dc, x as Number, y as Number, label as String, value as String) as Void {
        pair(dc, x - pairWidth(dc, label, value) / 2, y, label, value, LIGHT_GREY);
    }

    private function pairWidth(dc as Dc, label as String, value as String) as Number {
        return dc.getTextWidthInPixels(label, _label) + LABEL_GAP + dc.getTextWidthInPixels(value, _quiet);
    }

    private function pair(dc as Dc, left as Number, y as Number, label as String, value as String, valueColor as Number) as Void {
        dc.setColor(MID_GREY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y - Graphics.getFontAscent(_label), _label, label, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(valueColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left + dc.getTextWidthInPixels(label, _label) + LABEL_GAP, y - Graphics.getFontAscent(_quiet), _quiet, value, Graphics.TEXT_JUSTIFY_LEFT);
    }

    //! drawText takes the top of the line; the layout is in baselines.
    private function text(dc as Dc, x as Number, baseline as Number, font as FontResource, color as Number, value as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, baseline - Graphics.getFontAscent(font), font, value, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
