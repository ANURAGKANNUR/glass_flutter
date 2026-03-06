/// Example app for liquid_glass_flutter.
library liquid_glass_example;

import 'package:flutter/material.dart';
import 'package:liquid_glass_flutter/liquid_glass_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassFilter.precache();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Liquid Glass Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LiquidGlassDemo(),
    );
  }
}

class LiquidGlassDemo extends StatefulWidget {
  const LiquidGlassDemo({super.key});

  @override
  State<LiquidGlassDemo> createState() => _LiquidGlassDemoState();
}

class _LiquidGlassDemoState extends State<LiquidGlassDemo> {
  double _distortion = 0.28;
  double _chromatic = 1.8;
  double _radius = 24.0;
  double _tint = 0.94;
  double _blur = 2.5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  // Pill-shaped glass bar (like the reference)
                  _buildPillGlassBar(context),
                  const SizedBox(height: 32),
                  Text(
                    'Liquid Glass',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Frosted blur + edge refraction',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                  const Spacer(),
                  _buildGlassCard(
                    title: 'Glass panel',
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tap animation played!'),
                        duration: Duration(milliseconds: 800),
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Tap me! The glass scales down on press and springs back. '
                        'Move the sliders to tweak distortion and chromatic strength.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGlassCard(
                    title: 'Controls',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _slider('Distortion', _distortion, 0.0, 0.6, (v) => setState(() => _distortion = v)),
                        _slider('Chromatic', _chromatic, 0.0, 4.0, (v) => setState(() => _chromatic = v)),
                        _slider('Blur', _blur, 0.0, 4.0, (v) => setState(() => _blur = v)),
                        _slider('Corner radius', _radius, 8.0, 48.0, (v) => setState(() => _radius = v)),
                        _slider('Tint', _tint, 0.8, 1.0, (v) => setState(() => _tint = v)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return CustomPaint(
      painter: _GradientBackgroundPainter(),
      size: Size.infinite,
    );
  }

  /// Pill-shaped glass bar — one pass: shader does frost + edge refraction.
  Widget _buildPillGlassBar(BuildContext context) {
    const double pillHeight = 72;
    const double radius = 999;
    return Center(
      child: LiquidGlassFilter(
        distortionStrength: _distortion,
        chromaticStrength: _chromatic,
        cornerRadius: radius,
        tint: _tint,
        blurRadius: _blur,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Container(
              height: pillHeight,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.22),
                    Colors.white.withOpacity(0.06),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.18),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _pillItem(icon: Icons.keyboard_command_key_rounded, label: 'Command'),
                  const SizedBox(width: 32),
                  _pillItem(icon: Icons.inbox_rounded, label: 'Inbox'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillItem({required IconData icon, required String label}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassCard({
    required String title,
    required Widget child,
    VoidCallback? onTap,
  }) {
    return LiquidGlassFilter(
      distortionStrength: _distortion,
      chromaticStrength: _chromatic,
      cornerRadius: _radius,
      tint: _tint,
      blurRadius: _blur,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.2),
                  Colors.white.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: value,
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          Text(
            value.toStringAsFixed(value >= 1 ? 0 : 2),
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _GradientBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    // Purple to deep blue gradient (reference style)
    const colors = [
      Color(0xFF6B4E9B),
      Color(0xFF5A3D7A),
      Color(0xFF2E1F4E),
      Color(0xFF1A0F2E),
    ];
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
    // Subtle diagonal lines for texture
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;
    const spacing = 40.0;
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(Offset(i, -10), Offset(i + size.height, size.height + 10), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
