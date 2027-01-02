import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FaceDelegate extends WatchUi.WatchFaceDelegate {
    private var _metrics as Metrics;

    function initialize(metrics as Metrics) {
        WatchFaceDelegate.initialize();
        _metrics = metrics;
    }

    //! Touch and hold on a metric opens Garmin's own view of it.
    function onPress(clickEvent as ClickEvent) as Boolean {
        var point = clickEvent.getCoordinates();
        var type = Zones.at(point[0], point[1], System.getClockTime().hour, _metrics.topRight());
        if (type == null) {
            return false;
        }
        try {
            Complications.exitTo(new Complications.Id(type));
            return true;
        } catch (e) {
            return false;
        }
    }
}
