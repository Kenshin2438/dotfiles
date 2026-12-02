pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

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

    // Component state colors derived from the active roles.
    readonly property color colSurfaceContainerLowHover: mix(colSurfaceContainerLow, colOnSurface, 0.92)
    readonly property color colOnSurfaceVariantInactive: mix(colSurfaceContainerLow, colOnSurfaceVariant, 0.45)

    // Text sizes in QML logical pixels.
    readonly property string mainFont: "Monaco"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int textExtraSmall: 11
    readonly property int textSmall: 12
    readonly property int textMedium: 13
    readonly property int textLarge: 14

    // Material 3 shape scale. Full rounding is calculated from the element's size.
    readonly property int cornerNone: 0
    readonly property int cornerExtraSmall: 4
    readonly property int cornerSmall: 8
    readonly property int cornerMedium: 12
    readonly property int cornerLarge: 16
    readonly property int cornerExtraLarge: 28

    // 4px grid with smaller steps for the dense desktop layout.
    readonly property int spaceNone: 0
    readonly property int spaceMicro: 2
    readonly property int spaceTight: 3
    readonly property int spaceExtraSmall: 4
    readonly property int spaceCompact: 6
    readonly property int spaceSmall: 8
    readonly property int spaceInset: 10
    readonly property int spaceMedium: 12
    readonly property int spaceEdge: 14
    readonly property int spaceLarge: 16
    readonly property int spaceExtraLarge: 24
    readonly property int spaceXXLarge: 32

    readonly property int iconExtraSmall: 12
    readonly property int iconSmall: 14
    readonly property int iconMedium: 16
    readonly property int iconLarge: 18
    readonly property int barHeight: 36
    readonly property int animationDuration: 200

    function role(name, fallback) {
        return palette?.[name] ?? fallback;
    }

    function mix(color1, color2, amount) {
        const c1 = Qt.color(color1);
        const c2 = Qt.color(color2);
        return Qt.rgba(amount * c1.r + (1 - amount) * c2.r,
            amount * c1.g + (1 - amount) * c2.g,
            amount * c1.b + (1 - amount) * c2.b,
            amount * c1.a + (1 - amount) * c2.a);
    }

    function transparentize(color, amount) {
        const c = Qt.color(color);
        return Qt.rgba(c.r, c.g, c.b, c.a * (1 - amount));
    }

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME")}/quickshell/user/generated/colors.json`
        watchChanges: true
        onLoaded: root.palette = JSON.parse(text())
        onFileChanged: reload()
    }
}
