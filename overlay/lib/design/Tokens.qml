import QtQuick
import qs.Commons

// Velunori's palette, resolved from the running Omarchy theme. Keeps the
// desktop's paper/ink pair, accent and font instead of Velunori's graphite
// and lavender, and follows a live theme switch with no reload.
QtObject {
    property string accentName: "lavender"
    readonly property color accent: Color.accent
    readonly property color secondaryAccent: Util.mix(Color.accent, Color.foreground, 0.4)
    readonly property color text: Color.foreground
    readonly property color muted: Color.muted
    readonly property color background: Color.background
    readonly property color surface: Util.mix(Color.background, Color.foreground, 0.07)
    readonly property color border: Util.alpha(Color.foreground, 0.16)
    readonly property color danger: Color.urgent
    readonly property int radius: 18
    readonly property int barHeight: 40
    readonly property int edgeGap: 12
    readonly property int spacing: 12
    readonly property int duration: 180
    readonly property string fontFamily: Style.font.family
}
