// FaustUIGrid.swift

import SwiftUI

/// Size of one layout grid unit in points. Widget sizes are defined in FaustUILayout.
public enum FaustUIGrid {
    /// Smallest grid, same as in the JS UI
    public static let minimum: CGFloat = 40
    /// The JS UI has no upper limit; this keeps small UIs from filling the whole pane
    public static let maximum: CGFloat = 64

    /// Largest grid that fits the UI into the available space, within the limits
    public static func fitting(_ ui: [FaustUI], in size: CGSize) -> CGFloat {
        let layout = FaustUILayout.layout(ui)
        guard layout.width > 0, layout.height > 0 else { return minimum }
        let fit = min(size.width / CGFloat(layout.width), size.height / CGFloat(layout.height))
        return min(max(fit, minimum), maximum)
    }
}

private struct FaustGridKey: EnvironmentKey {
    static let defaultValue: CGFloat = FaustUIGrid.minimum
}

extension EnvironmentValues {
    var faustGrid: CGFloat {
        get { self[FaustGridKey.self] }
        set { self[FaustGridKey.self] = newValue }
    }
}
