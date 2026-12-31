import Toybox.Complications;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FaceDelegate extends WatchUi.WatchFaceDelegate {
    function initialize() {
        WatchFaceDelegate.initialize();
    }

    //! Touch and hold on a metric opens Garmin's own view of it.
    function onPress(clickEvent as ClickEvent) as Boolean {
        var point = clickEvent.getCoordinates();
        var type = Zones.at(point[0], point[1], System.getClockTime().hour);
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
