import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';

class NoInternetDialog extends StatelessWidget {
  const NoInternetDialog({
    super.key,
    required this.onRetry,
    required this.isChecking,
  });

  final VoidCallback onRetry;
  final bool isChecking;

  static const navy = VisionColors.primaryText;
  static const blue = VisionColors.oceanBlue;
  static const gold = VisionColors.warmGold;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? VisionColors.darkPrimaryText : navy;
    final mutedColor = isDark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;

    return PopScope(
      canPop: false,
      child: Dialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          VisionColors.darkSecondarySurface,
                          VisionColors.darkCard,
                        ]
                      : const [
                          VisionColors.cardBackground,
                          VisionColors.secondarySurface,
                        ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark
                      ? VisionColors.darkBorder
                      : VisionColors.cardBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: _wifiIcon(isDark)),
                    const SizedBox(height: 22),
                    Text(
                      'Internet Connection Required',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Please connect to the internet to continue using Vision Class.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.55,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? VisionColors.darkSecondarySurface
                            : VisionColors.secondarySurface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: isDark ? VisionColors.darkPrimary : blue,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Your progress is safe. The application will automatically resume once your internet connection is restored.',
                              style: TextStyle(fontSize: 12, color: textColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: isChecking ? null : onRetry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark
                              ? VisionColors.darkPrimary
                              : VisionColors.oceanBlue,
                          foregroundColor: isDark
                              ? VisionColors.darkBackground
                              : VisionColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isChecking)
                              const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: gold,
                                ),
                              )
                            else
                              const Icon(Icons.refresh_rounded, color: gold),
                            const SizedBox(width: 10),
                            Text(
                              isChecking
                                  ? 'Checking Connection...'
                                  : 'Retry Connection',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    Text(
                      isChecking
                          ? 'Checking internet connection...'
                          : 'Waiting for internet connection...',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: mutedColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _wifiIcon(bool isDark) => SizedBox(
    width: 106,
    height: 106,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              colors: isDark
                  ? const [
                      VisionColors.darkSecondarySurface,
                      VisionColors.darkCard,
                    ]
                  : const [VisionColors.softMint, VisionColors.softBlue],
            ),
            border: Border.all(
              color: isDark
                  ? VisionColors.darkBorder
                  : VisionColors.cardBorder,
            ),
          ),
          child: Icon(
            Icons.wifi_off_rounded,
            size: 52,
            color: isDark ? VisionColors.darkPrimary : navy,
          ),
        ),
        Positioned(
          right: 0,
          bottom: 3,
          child: Container(
            width: 33,
            height: 33,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: VisionColors.error,
              border: Border.all(
                color: isDark
                    ? VisionColors.darkCard
                    : VisionColors.cardBackground,
                width: 3,
              ),
            ),
            child: const Icon(Icons.priority_high_rounded, color: Colors.white),
          ),
        ),
      ],
  );
}
