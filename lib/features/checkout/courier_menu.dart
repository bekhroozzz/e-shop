part of 'courier_form.dart';

class _Pick extends StatelessWidget {
  const _Pick({
    super.key,
    required this.text,
    required this.placeholder,
    required this.error,
    required this.open,
    required this.onTap,
  });

  final String text;
  final bool placeholder;
  final bool error;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : placeholder
        ? AppColors.textPrimaryDisabled
        : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error
              ? AppColors.backgroundError
              : open
              ? AppColors.backgroundSecondary
              : AppColors.backgroundBase,
          border: Border(
            bottom: BorderSide(
              color: error ? AppColors.error : AppColors.controlSecondary,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.textS.copyWith(color: color),
                ),
              ),
              Transform.rotate(
                angle: open ? 3.1416 : 0,
                child: SvgPicture.asset(
                  'assets/icons/select_chevron.svg',
                  width: AppSpacing.s16,
                  height: AppSpacing.s16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow {
  const _MenuRow(
    this.title, {
    required this.onTap,
    this.trailing,
    this.selected = false,
    this.onTrailing,
  });

  final String title;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onTrailing;
}

/// Menu painted over the blocks below the field, only as wide as its text.
class _AnchorMenu extends StatefulWidget {
  const _AnchorMenu({
    required this.open,
    required this.rows,
    required this.child,
  });

  final bool open;
  final List<_MenuRow> rows;
  final Widget child;

  @override
  State<_AnchorMenu> createState() => _AnchorMenuState();
}

class _AnchorMenuState extends State<_AnchorMenu> {
  final _link = LayerLink();
  final _target = GlobalKey();
  final _portal = OverlayPortalController();
  var _queued = false;
  var _width = 0.0;

  @override
  void didUpdateWidget(_AnchorMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open != oldWidget.open) _sync();
  }

  void _sync() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      final box = _target.currentContext?.findRenderObject();
      if (box is RenderBox && box.hasSize) _width = box.size.width;
      if (widget.open && _width > 0) {
        _portal.show();
      } else {
        _portal.hide();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) {
        return CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomLeft,
          followerAnchor: Alignment.topLeft,
          showWhenUnlinked: false,
          child: UnconstrainedBox(
            alignment: Alignment.topLeft,
            child: _Menu(rows: widget.rows, width: _width),
          ),
        );
      },
      child: CompositedTransformTarget(
        link: _link,
        child: KeyedSubtree(key: _target, child: widget.child),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.rows, required this.width});

  final List<_MenuRow> rows;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 240),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.backgroundBase,
            boxShadow: AppShadows.bottom,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
            children: [
              for (final row in rows)
                ColoredBox(
                  color: row.selected
                      ? AppColors.backgroundSecondary
                      : AppColors.backgroundBase,
                  child: GestureDetector(
                    onTap: row.onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.textS,
                            ),
                          ),
                          if (row.trailing != null) ...[
                            const SizedBox(width: AppSpacing.s4),
                            GestureDetector(
                              onTap: row.onTrailing ?? row.onTap,
                              child: Text(
                                row.trailing!.toUpperCase(),
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
