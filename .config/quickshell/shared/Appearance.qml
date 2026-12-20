pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Matugen expands ~ in output_path, but not $XDG_STATE_HOME.
    readonly property string generatedDir: `${Quickshell.env("HOME")}/.local/state/quickshell/user/generated`
    property var palette: ({})

    // Material 3 roles from Matugen, with a complete dark fallback (seed #6750a4).
    readonly property color colPrimary: role("primary", "#cfbdfe")
    readonly property color colOnPrimary: role("on_primary", "#36275d")
    readonly property color colPrimaryContainer: role("primary_container", "#4d3d75")
    readonly property color colOnPrimaryContainer: role("on_primary_container", "#e9ddff")
    readonly property color colPrimaryFixed: role("primary_fixed", "#e9ddff")
    readonly property color colPrimaryFixedDim: role("primary_fixed_dim", "#cfbdfe")
    readonly property color colOnPrimaryFixed: role("on_primary_fixed", "#201047")
    readonly property color colOnPrimaryFixedVariant: role("on_primary_fixed_variant", "#4d3d75")

    readonly property color colSecondary: role("secondary", "#cbc2db")
    readonly property color colOnSecondary: role("on_secondary", "#332d41")
    readonly property color colSecondaryContainer: role("secondary_container", "#4a4458")
    readonly property color colOnSecondaryContainer: role("on_secondary_container", "#e8def8")
    readonly property color colSecondaryFixed: role("secondary_fixed", "#e8def8")
    readonly property color colSecondaryFixedDim: role("secondary_fixed_dim", "#cbc2db")
    readonly property color colOnSecondaryFixed: role("on_secondary_fixed", "#1e192b")
    readonly property color colOnSecondaryFixedVariant: role("on_secondary_fixed_variant", "#4a4458")

    readonly property color colTertiary: role("tertiary", "#efb8c8")
    readonly property color colOnTertiary: role("on_tertiary", "#4a2532")
    readonly property color colTertiaryContainer: role("tertiary_container", "#633b48")
    readonly property color colOnTertiaryContainer: role("on_tertiary_container", "#ffd9e3")
    readonly property color colTertiaryFixed: role("tertiary_fixed", "#ffd9e3")
    readonly property color colTertiaryFixedDim: role("tertiary_fixed_dim", "#efb8c8")
    readonly property color colOnTertiaryFixed: role("on_tertiary_fixed", "#31101d")
    readonly property color colOnTertiaryFixedVariant: role("on_tertiary_fixed_variant", "#633b48")

    readonly property color colError: role("error", "#ffb4ab")
    readonly property color colOnError: role("on_error", "#690005")
    readonly property color colErrorContainer: role("error_container", "#93000a")
    readonly property color colOnErrorContainer: role("on_error_container", "#ffdad6")

    readonly property color colBackground: role("background", "#141218")
    readonly property color colOnBackground: role("on_background", "#e6e0e9")
    readonly property color colSurface: role("surface", "#141218")
    readonly property color colOnSurface: role("on_surface", "#e6e0e9")
    readonly property color colSurfaceVariant: role("surface_variant", "#49454e")
    readonly property color colOnSurfaceVariant: role("on_surface_variant", "#cac4cf")
    readonly property color colSurfaceDim: role("surface_dim", "#141218")
    readonly property color colSurfaceBright: role("surface_bright", "#3b383e")
    readonly property color colSurfaceContainerLowest: role("surface_container_lowest", "#0f0d13")
    readonly property color colSurfaceContainerLow: role("surface_container_low", "#1d1b20")
    readonly property color colSurfaceContainer: role("surface_container", "#211f24")
    readonly property color colSurfaceContainerHigh: role("surface_container_high", "#2b292f")
    readonly property color colSurfaceContainerHighest: role("surface_container_highest", "#36343a")
    readonly property color colSurfaceTint: role("surface_tint", "#cfbdfe")
    readonly property color colInverseSurface: role("inverse_surface", "#e6e0e9")
    readonly property color colInverseOnSurface: role("inverse_on_surface", "#322f35")
    readonly property color colInversePrimary: role("inverse_primary", "#65558f")
    readonly property color colOutline: role("outline", "#948f99")
    readonly property color colOutlineVariant: role("outline_variant", "#49454e")
    readonly property color colScrim: role("scrim", "#000000")
    readonly property color colShadow: role("shadow", "#000000")

    // Text sizes in QML logical pixels.
    readonly property string mainFont: "monospace"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int textSmall: 11
    readonly property int textMedium: 12
    readonly property int textLarge: 14

    readonly property int spaceSmall: 2
    readonly property int spaceMedium: 4
    readonly property int spaceLarge: 8

    readonly property int iconMedium: 16

    readonly property int barHeight: 40
    readonly property int barGroupHeight: 30
    readonly property int barSpacing: 10
    readonly property int animationDuration: 200

    function role(name, fallback) {
        return palette?.[name] ?? fallback;
    }

    function transparentize(color, amount) {
        const c = Qt.color(color);
        return Qt.rgba(c.r, c.g, c.b, c.a * (1 - amount));
    }

    FileView {
        path: `${root.generatedDir}/colors.json`
        watchChanges: true
        onLoaded: root.palette = JSON.parse(text())
        onFileChanged: reload()
    }
}
