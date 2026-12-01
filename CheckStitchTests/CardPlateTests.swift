@testable import CheckStitch
import SwiftUI
import Testing

/// Pins the `CardPlate` decisions headlessly — the rendered paint and shape
/// can't be asserted, so the constants that drive them get the tests instead
/// (mirrors `ChecklistWidthTests`).
struct CardPlateTests {
    /// Off-white plate keeps the dark rows legible over a photo in light mode.
    @Test
    func plateFillIsOffWhiteInLightMode() {
        #expect(CardPlate.plateFill(for: .light) == Color(red: 0.96, green: 0.95, blue: 0.94))
    }

    /// Black plate keeps the light rows legible over a photo in dark mode.
    @Test
    func plateFillIsBlackInDarkMode() {
        #expect(CardPlate.plateFill(for: .dark) == Color.black)
    }

    /// The checklist plate radius matches the app's other rounded chrome
    /// (the selection action plates). The rendered shape can't be
    /// asserted headlessly — tests assert this decision instead.
    @Test
    func plateCornerRadiusIsFourteenPoints() {
        #expect(CardPlate.cornerRadius == 14)
    }

    /// The selection action plates are solid white in light mode so the plates
    /// read as chips over the wallpaper or photo.
    @Test
    func iconPlateFillIsWhiteInLightMode() {
        #expect(CardPlate.iconPlateFill(for: .light) == Color.white)
    }

    /// Dark mode gives the selection action plates a solid black plate so the
    /// blue tint stroke stays crisp over a dark background or photo.
    @Test
    func iconPlateFillIsBlackInDarkMode() {
        #expect(CardPlate.iconPlateFill(for: .dark) == Color.black)
    }

    /// The card borders are black in light mode so they read with the
    /// black glyphs and labels instead of clashing with the blue tint.
    @Test
    func borderIsBlackInLightMode() {
        #expect(CardPlate.border(for: .light) == Color.black)
    }

    /// Dark mode keeps the blue border so the ring stays crisp over the black
    /// plate, matching the blue glyph treatment.
    @Test
    func borderIsBlueInDarkMode() {
        #expect(CardPlate.border(for: .dark) == Color.blue)
    }
}