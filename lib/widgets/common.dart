import 'package:flutter/material.dart';

import '../models/weather.dart';

class AppColors {
  static const Color background = Color(0xFFF3F4F6);
  static const Color surface = Colors.white;
  static const Color accent = Color(0xFF0EA5E9);
  static const Color accentSoft = Color(0xFFE0F2FE);
}

class WeatherIcons {
  static const String sunny = 'assets/weather/sunny.png';
  static const String rainy = 'assets/weather/rainy.png';

  static String forPrecipitation(double precipitation) {
    if (precipitation >= 1) return rainy;
    return sunny;
  }
}

class MaxWidthContainer extends StatelessWidget {
  const MaxWidthContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: child,
      ),
    );
  }
}

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Gradient gradient = isDark
        ? const LinearGradient(
            colors: <Color>[
              Color(0xFF020617),
              Color(0xFF020617),
              Color(0xFF0B1120),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: <Color>[
              Color(0xFFF4F7FB),
              Color(0xFFDBEAFE),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      decoration: BoxDecoration(gradient: gradient),
      child: child,
    );
  }
}

class HoverCard extends StatefulWidget {
  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.baseColor,
    this.hoverColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? baseColor;
  final Color? hoverColor;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Color defaultBase = colorScheme.surface;
    final Color baseColor = widget.baseColor ?? defaultBase;
    final Color hoverColor =
        widget.hoverColor ?? baseColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        transform: _hovering
            ? (Matrix4.identity()..scale(1.015))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: _hovering ? hoverColor : baseColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hovering ? 0.10 : 0.04),
              blurRadius: _hovering ? 18 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            splashColor: colorScheme.primary.withOpacity(0.06),
            highlightColor: Colors.transparent,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class TemperatureLineChart extends StatefulWidget {
  const TemperatureLineChart({
    super.key,
    required this.data,
  });

  final List<HourlyWeather> data;

  @override
  State<TemperatureLineChart> createState() => _TemperatureLineChartState();
}

class _TemperatureLineChartState extends State<TemperatureLineChart> {
  int? _selectedIndex;

  void _updateSelectedFromPosition(Offset position, Size size) {
    if (widget.data.isEmpty || size.width <= 0) return;

    const double paddingLeft = 16;
    const double paddingRight = 16;
    const double paddingTop = 12;
    const double paddingBottom = 18;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    // Jika di luar area chart, jangan pilih apa-apa.
    if (position.dx < paddingLeft ||
        position.dx > size.width - paddingRight ||
        position.dy < paddingTop ||
        position.dy > size.height - paddingBottom) {
      setState(() {
        _selectedIndex = null;
      });
      return;
    }

    // Hitung index mendekati posisi X.
    final double relativeX =
        (position.dx - paddingLeft) / chartWidth;
    final int index = (relativeX * (widget.data.length - 1))
        .round()
        .clamp(0, widget.data.length - 1);

    // Hitung posisi Y garis untuk index tersebut.
    final List<double> temps =
        widget.data.map((HourlyWeather e) => e.temperature).toList();
    double minTemp = temps.reduce((double a, double b) => a < b ? a : b);
    double maxTemp = temps.reduce((double a, double b) => a > b ? a : b);

    if (minTemp == maxTemp) {
      minTemp -= 1;
      maxTemp += 1;
    }

    final double norm =
        (widget.data[index].temperature - minTemp) / (maxTemp - minTemp);
    final double lineY =
        paddingTop + (1 - norm) * chartHeight;

    // Hanya aktif jika cursor cukup dekat dengan garis.
    const double hitTolerance = 14;
    final double distanceY = (position.dy - lineY).abs();

    setState(() {
      _selectedIndex = distanceY <= hitTolerance ? index : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    if (widget.data.isEmpty) {
      return Text(
        'Belum ada data statistik yang bisa digambar.',
        style: TextStyle(
          fontSize: 13,
          color: colorScheme.onSurfaceVariant,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final Size paintSize = Size(width, 180);

        final HourlyWeather? selected =
            _selectedIndex != null && _selectedIndex! < widget.data.length
                ? widget.data[_selectedIndex!]
                : null;

        String subtitle;
        if (selected != null) {
          final String timeLabel =
              '${selected.time.day.toString().padLeft(2, '0')}/'
              '${selected.time.month.toString().padLeft(2, '0')} '
              '${selected.time.hour.toString().padLeft(2, '0')}:00';
          subtitle =
              'Jam $timeLabel • Suhu ${selected.temperature.toStringAsFixed(1)}°C • '
              'Kelembapan ${selected.humidity}%';
        } else {
          subtitle =
              'Arahkan kursor atau sentuh garis untuk melihat detail suhu per jam.';
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Grafik suhu (berdasarkan jam)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colorScheme.onBackground,
              ),
            ),
            const SizedBox(height: 8),
            MouseRegion(
              onHover: (event) =>
                  _updateSelectedFromPosition(event.localPosition, paintSize),
              onExit: (_) {
                setState(() {
                  _selectedIndex = null;
                });
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _updateSelectedFromPosition(
                  details.localPosition,
                  paintSize,
                ),
                child: CustomPaint(
                  size: paintSize,
                  painter: _TemperatureLinePainter(
                    data: widget.data,
                    selectedIndex: _selectedIndex,
                    colorScheme: colorScheme,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TemperatureLinePainter extends CustomPainter {
  _TemperatureLinePainter({
    required this.data,
    required this.selectedIndex,
    required this.colorScheme,
  });

  final List<HourlyWeather> data;
  final int? selectedIndex;
  final ColorScheme colorScheme;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }

    const double paddingLeft = 16;
    const double paddingRight = 16;
    const double paddingTop = 12;
    const double paddingBottom = 18;

    final double chartWidth = size.width - paddingLeft - paddingRight;
    final double chartHeight = size.height - paddingTop - paddingBottom;

    if (chartWidth <= 0 || chartHeight <= 0) {
      return;
    }

    final List<double> temps =
        data.map((HourlyWeather e) => e.temperature).toList();
    double minTemp = temps.reduce((double a, double b) => a < b ? a : b);
    double maxTemp = temps.reduce((double a, double b) => a > b ? a : b);

    if (minTemp == maxTemp) {
      minTemp -= 1;
      maxTemp += 1;
    }

    Offset pointForIndex(int index) {
      final double t = data.length == 1 ? 0 : index / (data.length - 1);
      final double x = paddingLeft + t * chartWidth;
      final double norm =
          (data[index].temperature - minTemp) / (maxTemp - minTemp);
      final double y = paddingTop + (1 - norm) * chartHeight;
      return Offset(x, y);
    }

    final Paint gridPaint = Paint()
      ..color = colorScheme.onSurface.withOpacity(0.08)
      ..strokeWidth = 1;

    final double midY = paddingTop + chartHeight / 2;
    canvas.drawLine(
      Offset(paddingLeft, midY),
      Offset(size.width - paddingRight, midY),
      gridPaint,
    );

    final Path linePath = Path();
    for (int i = 0; i < data.length; i++) {
      final Offset p = pointForIndex(i);
      if (i == 0) {
        linePath.moveTo(p.dx, p.dy);
      } else {
        linePath.lineTo(p.dx, p.dy);
      }
    }

    final Paint linePaint = Paint()
      ..color = colorScheme.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, linePaint);

    final Paint pointPaint = Paint()
      ..color = colorScheme.primary
      ..style = PaintingStyle.fill;
    for (int i = 0; i < data.length; i++) {
      final Offset p = pointForIndex(i);
      canvas.drawCircle(p, 3, pointPaint);
    }

    if (selectedIndex != null &&
        selectedIndex! >= 0 &&
        selectedIndex! < data.length) {
      final Offset sp = pointForIndex(selectedIndex!);

      final Paint highlightLinePaint = Paint()
        ..color = colorScheme.primary.withOpacity(0.3)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(sp.dx, paddingTop),
        Offset(sp.dx, size.height - paddingBottom),
        highlightLinePaint,
      );

      final Paint highlightFill = Paint()..color = colorScheme.primary;
      final Paint highlightHalo = Paint()
        ..color = colorScheme.primary.withOpacity(0.25);

      canvas.drawCircle(sp, 6, highlightFill);
      canvas.drawCircle(sp, 10, highlightHalo);
    }
  }

  @override
  bool shouldRepaint(covariant _TemperatureLinePainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.colorScheme != colorScheme;
  }
}

class BulletItem extends StatelessWidget {
  const BulletItem({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
