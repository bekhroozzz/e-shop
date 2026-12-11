import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum TooltipTail { up, down }

enum TooltipAlign { start, end, center }

/// Black label from the Tooltip component. The tail is 8×4, 16px in from
/// the start or the end. [TooltipAlign.center] puts it in the middle.
class AppTooltip extends StatelessWidget {
  const AppTooltip({
    super.key,
    required this.message,
    required this.tail,
    required this.align,
  });

  final String message;
  final TooltipTail tail;
  final TooltipAlign align;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: switch (align) {
        TooltipAlign.start => CrossAxisAlignment.start,
        TooltipAlign.end => CrossAxisAlignment.end,
        TooltipAlign.center => CrossAxisAlignment.center,
      },
      children: [
        if (tail == TooltipTail.up) _arrow(),
        ColoredBox(
          color: AppColors.controlPrimary,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Text(
              message,
              style: AppTextStyles.textM.copyWith(
                color: AppColors.textInversion,
              ),
            ),
          ),
        ),
        if (tail == TooltipTail.down) _arrow(),
      ],
    );
  }

  Widget _arrow() {
    return Padding(
      padding: EdgeInsets.only(
        left: align == TooltipAlign.start ? 16 : 0,
        right: align == TooltipAlign.end ? 16 : 0,
      ),
      child: CustomPaint(
        size: const Size(8, 4),
        painter: _Tail(up: tail == TooltipTail.up),
      ),
    );
  }
}

class _Tail extends CustomPainter {
  const _Tail({required this.up});

  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width, 0)
            ..lineTo(size.width / 2, size.height));
    canvas.drawPath(path..close(), Paint()..color = AppColors.controlPrimary);
  }

  @override
  bool shouldRepaint(covariant _Tail oldDelegate) => oldDelegate.up != up;
}
