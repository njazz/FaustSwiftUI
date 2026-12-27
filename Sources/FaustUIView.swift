// FaustUIView.swift

import SwiftUI

public struct FaustUIView<ViewModelType: FaustUIValueBinding>: View {
    public let ui: [FaustUI]
    public let grid: CGFloat?
    @ObservedObject public var viewModel: ViewModelType

    /// - Parameter grid: size of one grid unit in points, see `FaustUIGrid.fitting(_:in:)`.
    ///   Without it the UI has the classic look of the versions before 0.0.7.
    public init(ui: [FaustUI], viewModel: ViewModelType, grid: CGFloat? = nil) {
        self.ui = ui
        self.viewModel = viewModel
        self.grid = grid
    }

    @ViewBuilder
    public var body: some View {
        if let grid = grid {
            FaustGridView(ui: ui, viewModel: viewModel, grid: grid)
        } else {
            // CLASSIC: see Sources/Classic/README.md for how to remove it
            FaustClassicView(ui: ui, viewModel: viewModel)
        }
    }
}

extension FaustUIValueBinding {
    /// Value of an item. Starts at the item's `init` value until the view model has one.
    func binding(for item: FaustUI) -> Binding<Double> {
        let address = item.address ?? ""
        // Buttons and checkboxes have no range in the JSON and start at 0
        let fallback = item.min == nil ? 0 : item.defaultValue
        return Binding(
            get: { self.getValue(for: address, default: fallback) },
            set: { self.setValue($0, for: address) }
        )
    }
}
