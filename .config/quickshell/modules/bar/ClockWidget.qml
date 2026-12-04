import Quickshell
import qs.modules.common.widgets

StyledText {
    text: Qt.formatDateTime(clock.date, "yyyy/MM/dd HH:mm")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
