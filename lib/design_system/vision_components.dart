import 'package:material_ui/material_ui.dart';

import 'vision_colors.dart';
import 'vision_motion.dart';
import 'vision_spacing.dart';

class VisionScreenBody extends StatelessWidget {
  const VisionScreenBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(VisionSpacing.screen),
    children: children,
  );
}

class VisionSectionTitle extends StatelessWidget {
  const VisionSectionTitle(this.title, {super.key, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      ?action,
    ],
  );
}

class VisionCard extends StatelessWidget {
  const VisionCard({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(VisionSpacing.card),
        child: child,
      ),
    ),
  );
}

class VisionPremiumBanner extends StatelessWidget {
  const VisionPremiumBanner({
    super.key,
    required this.title,
    required this.description,
    this.action,
    this.icon = Icons.school_outlined,
    this.backgroundGradient,
    this.foregroundColor,
  });

  final String title;
  final String description;
  final Widget? action;
  final IconData icon;
  final Gradient? backgroundGradient;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground =
        foregroundColor ??
        (dark ? VisionColors.darkPrimaryText : VisionColors.primaryText);
    final gradient =
        backgroundGradient ??
        (dark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  VisionColors.darkSecondarySurface,
                  VisionColors.darkCard,
                ],
              )
            : VisionColors.premiumGradient);

    return Container(
      padding: const EdgeInsets.all(VisionSpacing.card),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(VisionSpacing.bannerRadius),
        border: Border.all(
          color: dark ? VisionColors.darkBorder : VisionColors.cardBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: foreground),
                ),
                const SizedBox(height: VisionSpacing.small),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: foreground.withValues(alpha: 0.78)),
                ),
                if (action != null) ...[
                  const SizedBox(height: VisionSpacing.item),
                  action!,
                ],
              ],
            ),
          ),
          const SizedBox(width: VisionSpacing.item),
          Icon(
            icon,
            size: 56,
            color: dark ? VisionColors.darkSage : VisionColors.sageGreen,
          ),
        ],
      ),
    );
  }
}

enum VisionStatus { correct, incorrect, review, warning }

class VisionStatusLabel extends StatelessWidget {
  const VisionStatusLabel({
    super.key,
    required this.label,
    required this.status,
  });
  final String label;
  final VisionStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      VisionStatus.correct => (
        VisionColors.emeraldGreen,
        Icons.check_circle_outline,
      ),
      VisionStatus.incorrect => (
        VisionColors.crimsonRed,
        Icons.cancel_outlined,
      ),
      VisionStatus.review => (VisionColors.purple, Icons.bookmark_outline),
      VisionStatus.warning => (
        VisionColors.orange,
        Icons.warning_amber_outlined,
      ),
    };
    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class VisionPressable extends StatefulWidget {
  const VisionPressable({super.key, required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  State<VisionPressable> createState() => _VisionPressableState();
}

class _VisionPressableState extends State<VisionPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: reduced || !_pressed ? 1 : 0.98,
        duration: VisionMotion.fast,
        child: widget.child,
      ),
    );
  }
}

class VisionBadge extends StatelessWidget {
  const VisionBadge({
    super.key,
    required this.label,
    this.color = VisionColors.royalBlue,
    this.textColor = VisionColors.white,
    this.icon,
  });

  final String label;
  final Color color;
  final Color textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class VisionStatCard extends StatelessWidget {
  const VisionStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.accentColor = VisionColors.royalBlue,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(VisionSpacing.card),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? VisionColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: VisionColors.deepNavy.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accentColor, size: 20),
          ),
          const SizedBox(height: VisionSpacing.small),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: VisionSpacing.tiny),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class VisionLiveExamBanner extends StatelessWidget {
  const VisionLiveExamBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onJoin,
  });

  final String title;
  final String subtitle;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final accent = dark ? VisionColors.darkPrimary : VisionColors.oceanBlue;

    return Container(
      padding: const EdgeInsets.all(VisionSpacing.card),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: dark
              ? const [VisionColors.darkSecondarySurface, VisionColors.darkCard]
              : const [VisionColors.softBlue, VisionColors.softMint],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
        border: Border.all(
          color: dark ? VisionColors.darkBorder : VisionColors.cardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: VisionColors.primaryText.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.sensors_outlined, color: accent, size: 28),
          ),
          const SizedBox(width: VisionSpacing.item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: VisionColors.goldenYellow,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'LIVE EXAMINATION',
                      style: TextStyle(
                        color: dark
                            ? VisionColors.darkSage
                            : VisionColors.sageGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: foreground.withValues(alpha: 0.78),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VisionSpacing.small),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: dark
                  ? VisionColors.darkBackground
                  : VisionColors.white,
              minimumSize: const Size(80, VisionSpacing.touchTarget),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: onJoin,
            child: const Text(
              'Join Test',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class VisionGoalCard extends StatelessWidget {
  const VisionGoalCard({
    super.key,
    required this.goalText,
    required this.completed,
    required this.total,
  });

  final String goalText;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.all(VisionSpacing.card),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? VisionColors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 5,
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? VisionColors.darkSecondarySurface
                      : VisionColors.softBlue,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? VisionColors.darkPrimary
                      : VisionColors.oceanBlue,
                ),
                Center(
                  child: Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: VisionSpacing.item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goalText,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '$completed / $total Questions Practiced Today',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: VisionColors.secondaryText),
                ),
              ],
            ),
          ),
          const Icon(Icons.bolt, color: VisionColors.goldenYellow, size: 28),
        ],
      ),
    );
  }
}
