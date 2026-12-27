# Classic look

The look of the versions before 0.0.7, used by `FaustUIView(ui:viewModel:)` without `grid:`. Nothing else in the package depends on this folder except the two places marked `CLASSIC`.

To remove it:

1. Delete this folder.
2. In `FaustUIView.swift`, replace `body` with `FaustGridView(ui: ui, viewModel: viewModel, grid: grid ?? FaustUIGrid.minimum)`.
3. In `FaustUITheme.swift`, remove `: FaustClassicTheme`.
4. In `Package.swift`, remove `exclude: ["Classic/README.md"]`.
5. Delete `Tests/FaustClassicTests.swift`.
