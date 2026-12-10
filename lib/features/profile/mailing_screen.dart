import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_error_state.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_refresh.dart';
import '../../core/widgets/app_switch.dart';
import '../../web_pages.dart';
import 'mailing.dart';

class MailingScreen extends ConsumerWidget {
  const MailingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mailings = ref.watch(mailingsProvider);
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      body: SafeArea(
        child: Column(
          children: [
            _Head(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(
              child: mailings.when(
                loading: () => const Center(child: AppLoader()),
                error: (error, _) => AppErrorState(
                  message: error is ApiException
                      ? error.message
                      : AppText.requestFailed,
                  onRetry: () => ref.invalidate(mailingsProvider),
                ),
                data: (items) => MailingView(
                  items: items,
                  onRefresh: () => refreshPage(
                    ref,
                    () => ref.read(mailingsProvider.notifier).reload(),
                  ),
                  onToggle: (id) async {
                    final message = await ref
                        .read(mailingsProvider.notifier)
                        .toggle(id);
                    if (message == null || !context.mounted) return;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(message)));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MailingView extends StatelessWidget {
  const MailingView({
    super.key,
    required this.items,
    required this.onToggle,
    required this.onRefresh,
  });

  final List<MailingItem> items;
  final ValueChanged<int> onToggle;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final groups = groupMailings(items);
    return AppRefresh(
      onRefresh: onRefresh,
      child: ListView(
        physics: appRefreshPhysics,
        children: [
          for (final group in groups) ...[
            _Group(group: group, onToggle: onToggle),
            const _Rule(),
          ],
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s40,
            ),
            child: Text(AppText.mailingNote, style: AppTextStyles.textS),
          ),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s24,
        AppSpacing.s16,
        AppSpacing.s16,
      ),
      child: SizedBox(
        height: AppSpacing.s24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              AppText.mailingTitle.toUpperCase(),
              textAlign: TextAlign.center,
              style: AppTextStyles.textM.copyWith(
                fontVariations: const [FontVariation.weight(700)],
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onTap: onBack,
                behavior: HitTestBehavior.opaque,
                child: SvgPicture.asset(
                  'assets/icons/auth_back.svg',
                  width: AppSpacing.s24,
                  height: AppSpacing.s24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.group, required this.onToggle});

  final MailingGroup group;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(group.title.toUpperCase(), style: AppTextStyles.textMSemibold),
          for (final item in group.items) ...[
            const SizedBox(height: AppSpacing.s20),
            _MailingRow(item: item, onToggle: () => onToggle(item.id)),
          ],
        ],
      ),
    );
  }
}

class _MailingRow extends StatelessWidget {
  const _MailingRow({required this.item, required this.onToggle});

  final MailingItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(item.name, style: AppTextStyles.textM)),
        AppSwitch(on: item.active, onTap: onToggle),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 25,
      child: Center(
        child: Divider(height: 1, thickness: 1, color: AppColors.controlBorder),
      ),
    );
  }
}
