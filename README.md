# liquid_glass_flutter

**Real iOS 26–style liquid distortion** for Flutter using a custom **FragmentShader**: lens refraction, edge chromatic aberration, and rounded glass panels. Goes far beyond simple blur-based glassmorphism.

## Features

- **GPU fragment shader** — Real-time lens distortion and chromatic aberration (no CPU bitmap tricks).
- **BackdropFilter integration** — Uses Flutter’s `ImageFilter.shader` so the effect runs on the content behind your widget.
- **Tunable** — Distortion strength, chromatic strength, corner radius, and tint.
- **Impeller-ready** — Built for `ImageFilter.shader` (Impeller). Gracefully falls back to the child if the shader fails to load.

## Getting started

### 1. Add the package

```yaml
dependencies:
  liquid_glass_flutter: ^0.0.1
```

### 2. (Optional) Precache the shader

For a smoother first frame, precache the shader before showing the effect:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassFilter.precache();
  runApp(MyApp());
}
```

### 3. Use the widget

Wrap any widget with `LiquidGlassFilter` so the content *behind* it is distorted and tinted:

```dart
LiquidGlassFilter(
  distortionStrength: 0.35,   // 0.0–1.0, lens bulge
  chromaticStrength: 2.0,     // RGB separation at edges
  cornerRadius: 16.0,
  tint: 0.92,                 // 1.0 = no darkening
  child: Container(
    padding: EdgeInsets.all(24),
    child: Text('Liquid glass panel'),
  ),
)
```

For a full “frosted + liquid” look, stack with a blur:

```dart
BackdropFilter(
  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
  child: LiquidGlassFilter(
    distortionStrength: 0.3,
    chromaticStrength: 1.5,
    child: YourContent(),
  ),
)
```

## How it works

The effect is implemented in a single **fragment shader** (`shaders/liquid_distortion.frag`):

1. **Rounded-rect SDF** — Decides which pixels are inside the “glass” panel.
2. **Lens distortion** — Uses a circular lens profile so the background is sampled with a radial offset (magnifying-glass style).
3. **Chromatic aberration** — R, G, and B are sampled at slightly different positions near the edges, mimicking dispersion through glass.

This matches the idea behind Apple’s Liquid Glass: real-time, position-dependent distortion driven by the GPU, not a static blurred bitmap.

## Testing and running the example

**Run unit tests:**

```bash
cd liquid_glass_flutter
flutter test
```

**Run the example app** (demo with sliders for distortion, chromatic strength, corner radius, tint):

```bash
cd liquid_glass_flutter/example
flutter pub get
flutter run
```

Then pick a device (e.g. macOS, iOS Simulator, Chrome). The example shows a gradient background with two liquid glass panels and live sliders to tweak the effect.

## Requirements

- **Flutter 3.0+** — the package compiles on 3.0+; the **liquid distortion** (lens + chromatic aberration) requires **Flutter 3.41+** and **Impeller**. On older Flutter or without Impeller, the widget still works but only shows the child (no shader effect).

## License

See the `LICENSE` file in this package.
