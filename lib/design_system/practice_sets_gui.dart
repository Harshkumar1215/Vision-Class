import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'vision_colors.dart';
import 'vision_motion.dart';
import '../services/local_learning_store.dart';

class PracticeSetsGUI extends StatefulWidget {
  final Future<void> Function(int setNumber)? onSetTap;
  final int classNumber;
  final String subject;
  final String chapter;
  final List<int> questionCounts;

  const PracticeSetsGUI({
    super.key,
    required this.classNumber,
    required this.subject,
    required this.chapter,
    required this.questionCounts,
    this.onSetTap,
  });

  @override
  State<PracticeSetsGUI> createState() => _PracticeSetsGUIState();
}

class _PracticeSetsGUIState extends State<PracticeSetsGUI> {
  final LocalLearningStore _store = LocalLearningStore();
  late Future<List<Map<String, dynamic>>> _progress;

  @override
  void initState() {
    super.initState();
    _progress = _loadProgress();
  }

  Future<List<Map<String, dynamic>>> _loadProgress() async {
    final progress = await _store.readRecord(widget.classNumber, 'progress');
    return List.generate(widget.questionCounts.length, (index) {
      final key = _store.practiceKey(
        subject: widget.subject,
        chapter: widget.chapter,
        setNumber: index + 1,
      );
      final record = progress[key];
      return record is Map ? Map<String, dynamic>.from(record) : {};
    });
  }

  Future<void> _openSet(int setNumber) async {
    await widget.onSetTap?.call(setNumber);
    if (mounted) setState(() => _progress = _loadProgress());
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questionCounts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No practice questions are available for this chapter yet.',
        ),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark
          ? VisionColors.darkBackground
          : VisionColors.appBackground,
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _progress,
            builder: (context, snapshot) {
              final progress =
                  snapshot.data ??
                  List.generate(
                    widget.questionCounts.length,
                    (_) => <String, dynamic>{},
                  );
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.questionCounts.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth < 310 || scale > 1.3
                      ? 1
                      : 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 140 + math.max(0.0, scale - 1) * 85,
                ),
                itemBuilder: (context, index) {
                  final setNumber = index + 1;
                  final data = progress[index];
                  final answers = data['answers'];
                  final attempted = answers is Map ? answers.length : 0;
                  final completed = data['completed'] == true;
                  final bestScore = data['bestScore'] is int
                      ? data['bestScore'] as int
                      : 0;

                  return _PracticeSetCard(
                    setNumber: setNumber,
                    questionCount: widget.questionCounts[index],
                    attempted: attempted,
                    bestScore: bestScore,
                    completed: completed,
                    onTap: () => _openSet(setNumber),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// =====================================================
// COMPACT 3D PRACTICE SET CARD
// =====================================================

class _PracticeSetCard extends StatelessWidget {
  final int questionCount;
  final int setNumber;
  final int attempted;
  final int bestScore;
  final bool completed;
  final VoidCallback onTap;

  const _PracticeSetCard({
    required this.questionCount,
    required this.setNumber,
    required this.attempted,
    required this.bestScore,
    required this.completed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ongoing = attempted > 0 && !completed;

    final progress = completed
        ? 1.0
        : (attempted / questionCount).clamp(0.0, 1.0).toDouble();

    const blue = VisionColors.oceanBlue;
    const green = VisionColors.success;

    final accent = completed ? green : blue;

    final textColor = isDark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;

    final secondaryColor = isDark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;

    final cardColor = isDark
        ? VisionColors.darkCard
        : VisionColors.cardBackground;

    final borderColor = ongoing
        ? blue
        : isDark
        ? VisionColors.darkBorder
        : VisionColors.cardBorder;

    final buttonColor = completed
        ? isDark
              ? VisionColors.darkSelectedOption
              : VisionColors.softMint
        : ongoing
        ? blue
        : isDark
        ? VisionColors.darkSecondarySurface
        : VisionColors.softBlue;

    final buttonTextColor = completed
        ? isDark
              ? VisionColors.darkSuccess
              : VisionColors.success
        : ongoing
        ? Colors.white
        : isDark
        ? VisionColors.darkPrimary
        : blue;

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : VisionMotion.standard,
      padding: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        color: completed
            ? isDark
                  ? VisionColors.darkSelectedOption
                  : VisionColors.softMint
            : isDark
            ? VisionColors.darkSecondarySurface
            : VisionColors.softBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: ongoing ? 1.4 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 3D NUMBER AND INFORMATION

                Expanded(
                  child: Row(
                    children: [
                      _ThreeDNumber(number: setNumber, completed: completed),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$questionCount MCQs',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              completed
                                  ? 'Completed'
                                  : ongoing
                                  ? 'Ongoing'
                                  : 'Not Started',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: completed
                                    ? isDark
                                          ? VisionColors.darkSuccess
                                          : green
                                    : ongoing
                                    ? isDark
                                          ? VisionColors.darkPrimary
                                          : blue
                                    : secondaryColor,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              completed
                                  ? 'Best: $bestScore/$questionCount'
                                  : '$attempted/$questionCount',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: secondaryColor,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // ANIMATED PROGRESS BAR
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 4,
                        backgroundColor: isDark
                            ? VisionColors.darkBorder
                            : VisionColors.secondarySurface,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 7),

                // ADAPTIVE PRACTICE BUTTON
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  height: 38,
                  decoration: BoxDecoration(
                    color: buttonColor,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        completed
                            ? Icons.refresh_rounded
                            : Icons.play_arrow_rounded,
                        size: 16,
                        color: buttonTextColor,
                      ),

                      const SizedBox(width: 4),

                      Flexible(
                        child: Text(
                          completed
                              ? 'Practice Again'
                              : ongoing
                              ? 'Resume Practice'
                              : 'Start Practice',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: buttonTextColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// PREMIUM 3D GRADIENT NUMBER TILE
// =====================================================

class _ThreeDNumber extends StatelessWidget {
  final int number;
  final bool completed;

  const _ThreeDNumber({required this.number, required this.completed});

  @override
  Widget build(BuildContext context) {
    final gradientStart = completed
        ? VisionColors.darkSage
        : VisionColors.softMint;

    final gradientEnd = completed
        ? VisionColors.success
        : VisionColors.oceanBlue;

    final depthColor = completed
        ? VisionColors.sageGreen
        : VisionColors.primaryText;

    return SizedBox(
      width: 56,
      height: 60,
      child: Transform.rotate(
        angle: -8 * math.pi / 180,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 3D DEPTH LAYER

            Positioned(
              top: 8,
              left: 4,
              right: 2,
              bottom: 2,
              child: Container(
                decoration: BoxDecoration(
                  color: depthColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            // FRONT GRADIENT LAYER
            Positioned(
              top: 3,
              left: 2,
              right: 4,
              bottom: 8,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [gradientStart, gradientEnd],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: gradientEnd.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'SET',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      Text(
                        number.toString().padLeft(2, '0'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // COMPLETION ICON
            if (completed)
              Positioned(
                top: -1,
                right: -2,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: VisionColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 11,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
