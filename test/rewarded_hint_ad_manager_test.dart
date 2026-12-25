import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/services/rewarded_hint_ad_manager.dart';

void main() {
  test('unlocks only after both reward and ad dismissal', () async {
    final gate = RewardedAdRewardGate();

    gate.markRewardEarned();

    expect(gate.outcomeIsComplete, isFalse);
    gate.markDismissed();
    expect(await gate.outcome, RewardedHintAdOutcome.rewarded);
  });

  test('accepts a reward callback received shortly after dismissal', () async {
    final gate = RewardedAdRewardGate(
      callbackGracePeriod: const Duration(milliseconds: 20),
    );

    gate.markDismissed();
    await Future<void>.delayed(const Duration(milliseconds: 1));
    gate.markRewardEarned();

    expect(await gate.outcome, RewardedHintAdOutcome.rewarded);
  });

  test('does not unlock when the ad is dismissed without a reward', () async {
    final gate = RewardedAdRewardGate(
      callbackGracePeriod: const Duration(milliseconds: 1),
    );

    gate.markDismissed();

    expect(await gate.outcome, RewardedHintAdOutcome.closedWithoutReward);
  });

  test('ignores duplicate callbacks and failed ads never unlock', () async {
    final failedGate = RewardedAdRewardGate();
    failedGate.markFailed();
    failedGate.markRewardEarned();
    failedGate.markDismissed();
    expect(await failedGate.outcome, RewardedHintAdOutcome.failed);

    final rewardedGate = RewardedAdRewardGate();
    rewardedGate.markRewardEarned();
    rewardedGate.markRewardEarned();
    rewardedGate.markDismissed();
    rewardedGate.markDismissed();
    expect(await rewardedGate.outcome, RewardedHintAdOutcome.rewarded);
  });
}
