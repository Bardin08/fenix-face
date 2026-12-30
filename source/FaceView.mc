import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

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
    private const LABEL_GAP = 7;

    // Always-on time moves to the next offset each minute. The steps are wider than a digit stroke,
    // so no pixel stays lit for more than two minutes.
    private const SHIFTS = [[-20, -50], [20, 50], [-20, 50], [20, -50]] as Array<Array<Number>>;

    private var _metrics as Metrics;
    private var _time as FontResource;
    private var _main as FontResource;
    private var _quiet as FontResource;
    private var _label as FontResource;

    function initialize() {
        WatchFace.initialize();
        _metrics = new Metrics();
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

        quietMetric(dc, 152, TOP_ROW_Y, "SLEEP", Format.number(_metrics.get(Complications.COMPLICATION_TYPE_SLEEP_SCORE)));
        quietMetric(dc, 299, TOP_ROW_Y, "RECOV", Format.hours(_metrics.get(Complications.COMPLICATION_TYPE_RECOVERY_TIME)));
        quietMetric(dc, 160, BOTTOM_ROW_Y, "KCAL", Format.number(_metrics.calories()));
        quietMetric(dc, 302, BOTTOM_ROW_Y, "TEMP", Format.degrees(_metrics.get(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE)));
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

    //! Label and value on one baseline, centred on x as a pair.
    private function quietMetric(dc as Dc, x as Number, y as Number, label as String, value as String) as Void {
        var labelWidth = dc.getTextWidthInPixels(label, _label);
        var width = labelWidth + LABEL_GAP + dc.getTextWidthInPixels(value, _quiet);
        var left = x - width / 2;
        dc.setColor(MID_GREY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y - Graphics.getFontAscent(_label), _label, label, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(LIGHT_GREY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left + labelWidth + LABEL_GAP, y - Graphics.getFontAscent(_quiet), _quiet, value, Graphics.TEXT_JUSTIFY_LEFT);
    }

    //! drawText takes the top of the line; the layout is in baselines.
    private function text(dc as Dc, x as Number, baseline as Number, font as FontResource, color as Number, value as String) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, baseline - Graphics.getFontAscent(font), font, value, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
