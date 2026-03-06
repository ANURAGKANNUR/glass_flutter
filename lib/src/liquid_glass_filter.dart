import 'dart:ui';

import 'package:flutter/widgets.dart';

/// iOS 26–style liquid distortion shader applied via [BackdropFilter].
///
/// Uses a custom [FragmentShader] for real-time lens distortion and
/// edge chromatic aberration. Requires Impeller; falls back to [child]
/// when unsupported.
///
/// When [onTap] is set, the widget is tappable and plays a scale-down
/// animation on press and spring-back on release.
class LiquidGlassFilter extends StatefulWidget {
  const LiquidGlassFilter({
    super.key,
    required this.child,
    this.distortionStrength = 0.28,
    this.chromaticStrength = 1.8,
    this.cornerRadius = 16.0,
    this.tint = 0.94,
    this.blurRadius = 2.0,
    this.clipBehavior = Clip.antiAlias,
    this.onTap,
    this.pressScale = 0.97,
    this.animationDuration = const Duration(milliseconds: 150),
  });

  final Widget child;

  /// Lens bulge intensity (0.0 = none, 1.0 = strong). Typical: 0.2–0.5.
  final double distortionStrength;

  /// RGB separation at edges (0.0 = none). Typical: 1.0–3.0.
  final double chromaticStrength;

  /// Corner radius in logical pixels for the glass shape.
  final double cornerRadius;

  /// Darkening factor (1.0 = no tint, 0.9 = 10% darker).
  final double tint;

  /// In-shader blur radius in pixels (0 = off). Adds frosted look. Typical: 1.5–3.
  final double blurRadius;

  final Clip clipBehavior;

  /// Called when the user taps the glass. When set, enables tap animation.
  final VoidCallback? onTap;

  /// Scale factor when pressed (1.0 = no change). Used when [onTap] is non-null.
  final double pressScale;

  /// Duration of press/release scale animation.
  final Duration animationDuration;

  /// Precaches the liquid distortion shader. Call from your app's init
  /// or before first use for smoother first frame.
  static Future<void> precache() async {
    await FragmentProgram.fromAsset(_shaderAsset);
  }

  static const String _shaderAsset =
      'packages/liquid_glass_flutter/shaders/liquid_distortion.frag';

  @override
  State<LiquidGlassFilter> createState() => _LiquidGlassFilterState();
}

class _LiquidGlassFilterState extends State<LiquidGlassFilter>
    with SingleTickerProviderStateMixin {
  FragmentProgram? _program;
  AnimationController? _scaleController;
  Animation<double>? _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadProgram();
    if (widget.onTap != null) {
      _scaleController = AnimationController(
        vsync: this,
        duration: widget.animationDuration,
      );
      _scaleAnimation = Tween<double>(
        begin: 1.0,
        end: widget.pressScale.clamp(0.5, 1.0),
      ).animate(CurvedAnimation(
        parent: _scaleController!,
        curve: Curves.easeInOut,
      ));
    }
  }

  @override
  void dispose() {
    _scaleController?.dispose();
    super.dispose();
  }

  Future<void> _loadProgram() async {
    try {
      final program = await FragmentProgram.fromAsset(
        LiquidGlassFilter._shaderAsset,
      );
      if (mounted) {
        setState(() => _program = program);
      }
    } catch (e, st) {
      if (mounted) {
        setState(() => _program = null);
      }
      debugPrint('LiquidGlassFilter: failed to load shader: $e');
      debugPrintStack(stackTrace: st);
    }
  }

  /// Calls [ImageFilter.shader] via dynamic invocation so this compiles on
  /// Flutter versions that don't yet have it (shader filter was added in 3.41).
  ImageFilter? _createShaderFilter(FragmentShader shader) {
    try {
      const dynamic imageFilterClass = ImageFilter;
      final fn = imageFilterClass.shader;
      if (fn != null) {
        return fn(shader) as ImageFilter;
      }
    } catch (_) {}
    return null;
  }

  Widget _buildGlassContent() {
    if (_program == null) {
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final shader = _program!.fragmentShader();
        shader.setFloat(2, widget.distortionStrength.clamp(0.0, 1.0));
        shader.setFloat(3, widget.chromaticStrength.clamp(0.0, 10.0));
        shader.setFloat(4, widget.cornerRadius);
        shader.setFloat(5, widget.tint.clamp(0.0, 1.0));
        shader.setFloat(6, widget.blurRadius.clamp(0.0, 5.0));

        final ImageFilter? filter = _createShaderFilter(shader);
        if (filter == null) {
          return widget.child;
        }

        final radius = widget.cornerRadius;
        return ClipRect(
          clipBehavior: widget.clipBehavior,
          child: BackdropFilter(
            filter: filter,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: widget.child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = _buildGlassContent();

    if (widget.onTap != null) {
      final scaleChild = (_scaleController != null && _scaleAnimation != null)
          ? AnimatedBuilder(
              animation: _scaleAnimation!,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation!.value,
                  alignment: Alignment.center,
                  child: child,
                );
              },
              child: content,
            )
          : content;
      content = GestureDetector(
        onTapDown: _scaleController != null
            ? (_) => _scaleController!.forward()
            : null,
        onTapUp: _scaleController != null
            ? (_) => _scaleController!.reverse()
            : null,
        onTapCancel:
            _scaleController != null ? () => _scaleController!.reverse() : null,
        onTap: widget.onTap,
        child: scaleChild,
      );
    }

    return content;
  }
}
