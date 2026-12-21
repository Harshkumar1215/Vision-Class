import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class NoInternetDialog extends StatelessWidget {
  const NoInternetDialog({
    super.key,
    required this.onRetry,
    required this.isChecking,
  });

  final VoidCallback onRetry;
  final bool isChecking;

  static const navy = Color(0xFF00264D);
  static const blue = Color(0xFF0074C8);
  static const gold = Color(0xFFFFCA08);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? const Color(0xFFF1F7FF) : navy;
    final mutedColor = isDark
        ? const Color(0xFFA7C3DF)
        : const Color(0xFF647D99);

    return PopScope(
      canPop: false,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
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
                      ? const [Color(0xFF1C3953), Color(0xFF142F48)]
                      : const [Color(0xFFFFFFFF), Color(0xFFF0F6FF)],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: isDark ? const Color(0xFF34536F) : Colors.white,
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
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
                            ? const Color(0xFF10283E)
                            : const Color(0xFFE8EFF8),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: isDark ? const Color(0xFF8EC5FF) : blue,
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
                              ? const Color(0xFF245A89)
                              : navy,
                          foregroundColor: Colors.white,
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
                  ? const [Color(0xFF345D82), Color(0xFF1B3853)]
                  : const [Colors.white, Color(0xFFDCE9F8), Color(0xFFB9D3F0)],
            ),
            border: Border.all(
              color: isDark ? const Color(0xFF527CA0) : Colors.white,
            ),
          ),
          child: Icon(
            Icons.wifi_off_rounded,
            size: 52,
            color: isDark ? const Color(0xFFD5E7F9) : navy,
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
              color: const Color(0xFFD93636),
              border: Border.all(
                color: isDark ? const Color(0xFF142F48) : Colors.white,
                width: 3,
              ),
            ),
            child: const Icon(Icons.priority_high_rounded, color: Colors.white),
          ),
        ),
      ],
    ),
  );
}
