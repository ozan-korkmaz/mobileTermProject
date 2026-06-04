import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ChainWidget extends StatelessWidget {
  final int streak;
  final int targetDays;
  final List<DateTime> completedDates;

  const ChainWidget({
    super.key,
    required this.streak,
    required this.targetDays,
    required this.completedDates,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: targetDays,
        itemBuilder: (context, i) {
          final dayNumber = i + 1;
          final isCompleted = i < streak;
          final isToday = i == streak;
          final hasNext = i < targetDays - 1;

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ChainLink(
                dayNumber: dayNumber,
                isCompleted: isCompleted,
                isToday: isToday,
              ),
              if (hasNext)
                _ChainConnector(isCompleted: isCompleted && i + 1 < streak),
            ],
          );
        },
      ),
    );
  }
}

class _ChainConnector extends StatelessWidget {
  final bool isCompleted;

  const _ChainConnector({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(14, 44),
      painter: _ChainLinkPainter(isCompleted: isCompleted),
    );
  }
}

class _ChainLinkPainter extends CustomPainter {
  final bool isCompleted;

  _ChainLinkPainter({required this.isCompleted});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isCompleted
          ? AppTheme.chainGold.withOpacity(0.8)
          : AppTheme.chainInactive.withOpacity(0.2)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Yatay bağlantı çizgisi
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ChainLink extends StatelessWidget {
  final int dayNumber;
  final bool isCompleted;
  final bool isToday;

  const _ChainLink({
    required this.dayNumber,
    required this.isCompleted,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isCompleted
            ? const LinearGradient(
                colors: [AppTheme.chainGold, Color(0xFFFFAA00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isCompleted ? null : Colors.transparent,
        border: Border.all(
          color: isCompleted
              ? AppTheme.chainGold
              : isToday
              ? AppTheme.primaryColor
              : AppTheme.chainInactive.withOpacity(0.3),
          width: isToday ? 2.5 : 1.5,
        ),
        boxShadow: isCompleted
            ? [
                BoxShadow(
                  color: AppTheme.chainGold.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? const Icon(Icons.link, size: 14, color: Colors.white)
            : isToday
            ? Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                ),
              )
            : Text(
                '$dayNumber',
                style: TextStyle(
                  fontSize: 9,
                  color: AppTheme.chainInactive.withOpacity(0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}
