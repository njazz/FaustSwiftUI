# FaustSwiftUI

This is a SwiftUI-based dynamic UI renderer for Faust DSP JSON metadata. It parses the Faust UI JSON structure and displays corresponding SwiftUI controls like sliders, toggles, buttons, bargraphs etc.

## Features

- ✅ JSON-driven layout
- ✅ Live binding via `@ObservedObject` with a `FaustUIViewModel`
- ✅ Dynamic layout from `vgroup`, `hgroup`, `tgroup` primitives
- ✅ UI-to-DSP input controls (`hslider`, `vslider`, `checkbox`, `button` ...)
- ✅ DSP-to-UI output monitors (`hbargraph`, `vbargraph`)
- ✅ Style metadata (`knob`, `menu`, `radio`, `led`, `numerical`)
- ✅ Default values from JSON (double click resets a control)
- ✅ Two looks: the grid layout of the original JS UI ([faust-ui](https://github.com/Fr0stbyteR/faust-ui)), and the classic look of the versions before 0.0.7

## Usage

```swift
let jsonData: Data = ... // Faust UI JSON from libfaust
let ui = try JSONDecoder().decode(FaustUIJSON.self, from: jsonData).ui ?? []

FaustUIView(ui: ui, viewModel: FaustUIViewModel(), grid: 48) // grid look
FaustUIView(ui: ui, viewModel: FaustUIViewModel())           // classic look
```

`grid` is the size of one grid unit in points. `FaustUIGrid.fitting(_:in:)` calculates it for the available space.

The classic look is separate from the rest of the package. `Sources/Classic/README.md` describes how to remove it.

### Themes

```swift
struct MyTheme: FaustWidgetTheme {
    var accentColor: Color { .orange } // everything else keeps its default
}

FaustUIView(ui: ui, viewModel: viewModel, grid: 48)
    .faustTheme(MyTheme())
```

### Updating from an older version

Existing code keeps compiling and keeps the classic look. What changes:

- Controls start at the `init` value of the JSON, not at the minimum, and a double click resets to it.
- Hidden items are no longer drawn.
- Number entries set the value when editing ends, not on every key.
- `menu`, `radio`, `led`, `numerical`, `unit`, `scale` and `tooltip` metadata is used.

## Supported Primitives

| Type         | Description                    | Implemented |
|--------------|--------------------------------|-------------|
| `vgroup`     | Vertical group                 | ✅          |
| `hgroup`     | Horizontal group               | ✅          |
| `tgroup`     | Tabbed group                   | ✅          |
| `hslider`    | Horizontal slider              | ✅          |
| `vslider`    | Vertical slider                | ✅          |
| `nentry`     | Number entry box               | ✅          |
| `button`     | Momentary push button          | ✅          |
| `checkbox`   | Toggle button                  | ✅          |
| `hbargraph`  | Horizontal bargraph            | ✅          |
| `vbargraph`  | Vertical bargraph              | ✅          |

## Supported Styles (via `[style:...]` metadata)

| Style         | Description                    | Implemented    |
|---------------|--------------------------------|----------------|
| `knob`        | Rotary knob                    | ✅             |
| `menu{...}`   | Dropdown menu                  | ✅             |
| `radio{...}`  | Radio button menu              | ✅             |
| `led`         | LED-style output               | ✅             |
| `numerical`   | Numerical value display        | ✅             |

## Supported Metadata

| Key        | Description           | Implemented |
|------------|-----------------------|-------------|
| `style`    | Widget style          | ✅          |
| `unit`     | Display value unit    | ✅          |
| `scale`    | Value scaling (`log`, `exp`) | ✅   |
| `tooltip`  | Tooltip               | ✅          |
| `hidden`   | Hidden components     | ✅          |

