import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobConfiguration {
  static const applicationId = 'ca-app-pub-6684577535342922~1655283745';
  static const testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  static const testResultInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const testSettingsBannerAdUnitId =
      'ca-app-pub-3940256099942544/9214589741';
  static const testSettingsNativeAdUnitId =
      'ca-app-pub-3940256099942544/2247696110';
  static const settingsBannerAdUnitId =
      'ca-app-pub-6684577535342922/2241927903';
  static const settingsNativeAdUnitId =
      'ca-app-pub-6684577535342922/5977992937';
  static const applicationSettingsBannerAdUnitId =
      'ca-app-pub-6684577535342922/3572989742';
  static const mcqHintBannerAdUnitId = 'ca-app-pub-6684577535342922/9223937529';
  static const resultInterstitialAdUnitId =
      'ca-app-pub-6684577535342922/5305387162';
  static const quizResultBannerAdUnitId =
      'ca-app-pub-6684577535342922/8116896106';
  static const mistakeReviewBannerAdUnitId =
      'ca-app-pub-6684577535342922/3056141113';
  static const examSectionBannerAdUnitId =
      'ca-app-pub-6684577535342922/1841105678';
  static const subjectSectionBannerAdUnitId =
      'ca-app-pub-6684577535342922/4724214497';
  static const subjectChapterNativeAdUnitId =
      'ca-app-pub-6684577535342922/7441519350';
  static const examSectionNativeAdUnitId =
      'ca-app-pub-6684577535342922/2579472279';
  static const applicationSettingsNativeAdUnitId =
      'ca-app-pub-6684577535342922/5077643109';
  static const examBannerAdUnitIds = [
    'ca-app-pub-6684577535342922/4891966967',
    'ca-app-pub-6684577535342922/6506274847',
    'ca-app-pub-6684577535342922/3796351025',
    'ca-app-pub-6684577535342922/5297134953',
    'ca-app-pub-6684577535342922/6909599522',
  ];
  static const _releaseRewardedAdUnitId = String.fromEnvironment(
    'REWARDED_HINT_AD_UNIT_ID',
  );

  static String get activeSettingsBannerAdUnitId =>
      kReleaseMode ? settingsBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeSettingsNativeAdUnitId =>
      kReleaseMode ? settingsNativeAdUnitId : testSettingsNativeAdUnitId;
  static String get activeApplicationSettingsBannerAdUnitId => kReleaseMode
      ? applicationSettingsBannerAdUnitId
      : testSettingsBannerAdUnitId;
  static String get activeMcqHintBannerAdUnitId =>
      kReleaseMode ? mcqHintBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeResultInterstitialAdUnitId => kReleaseMode
      ? resultInterstitialAdUnitId
      : testResultInterstitialAdUnitId;
  static String get activeQuizResultBannerAdUnitId =>
      kReleaseMode ? quizResultBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeMistakeReviewBannerAdUnitId =>
      kReleaseMode ? mistakeReviewBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeExamSectionBannerAdUnitId =>
      kReleaseMode ? examSectionBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeSubjectSectionBannerAdUnitId =>
      kReleaseMode ? subjectSectionBannerAdUnitId : testSettingsBannerAdUnitId;
  static String get activeSubjectChapterNativeAdUnitId =>
      kReleaseMode ? subjectChapterNativeAdUnitId : testSettingsNativeAdUnitId;
  static String get activeExamSectionNativeAdUnitId =>
      kReleaseMode ? examSectionNativeAdUnitId : testSettingsNativeAdUnitId;
  static String get activeApplicationSettingsNativeAdUnitId => kReleaseMode
      ? applicationSettingsNativeAdUnitId
      : testSettingsNativeAdUnitId;
  static List<String> get activeExamBannerAdUnitIds => kReleaseMode
      ? examBannerAdUnitIds
      : List<String>.filled(
          examBannerAdUnitIds.length,
          testSettingsBannerAdUnitId,
        );

  static String? get rewardedHintAdUnitId {
    if (!kReleaseMode) return testRewardedAdUnitId;
    final value = _releaseRewardedAdUnitId.trim();
    if (value.isEmpty ||
        value == 'INSERT_NEW_REWARDED_AD_UNIT_ID' ||
        !RegExp(r'^ca-app-pub-\d+/\d+$').hasMatch(value)) {
      return null;
    }
    return value;
  }
}

class AdMobConsentManager {
  AdMobConsentManager._();

  static final AdMobConsentManager instance = AdMobConsentManager._();
  Future<bool>? _initialization;
  Future<void>? _sdkInitialization;

  Future<bool> initialize() => _initialization ??= _initializeConsentAndAds();

  Future<bool> _initializeConsentAndAds() async {
    try {
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          maxAdContentRating: MaxAdContentRating.pg,
          ageRestrictedTreatment: AgeRestrictedTreatment.unspecified,
        ),
      );

      final updateError = await _requestConsentUpdate().timeout(
        const Duration(seconds: 20),
      );
      if (updateError == null) {
        FormError? formError;
        await ConsentForm.loadAndShowConsentFormIfRequired((error) {
          formError = error;
        }).timeout(const Duration(seconds: 20));
        if (formError != null) {
          _log(
            'Consent form error ${formError!.errorCode}: ${formError!.message}',
          );
        }
      } else {
        _log('Consent information update failed: $updateError');
      }
    } catch (error) {
      _log('Consent initialization failed: $error');
    }

    return _canRequestAdsAndInitializeSdk();
  }

  Future<FormError?> _requestConsentUpdate() {
    final completer = Completer<FormError?>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(tagForUnderAgeOfConsent: false),
      () {
        if (!completer.isCompleted) completer.complete(null);
      },
      (error) {
        if (!completer.isCompleted) completer.complete(error);
      },
    );
    return completer.future;
  }

  Future<bool> canRequestAds() async {
    await initialize();
    return await _canRequestAdsAndInitializeSdk();
  }

  Future<bool> _canRequestAdsAndInitializeSdk() async {
    try {
      final allowed = await ConsentInformation.instance.canRequestAds();
      if (!allowed) return false;
      _sdkInitialization ??= MobileAds.instance.initialize().then<void>((_) {});
      await _sdkInitialization;
      return true;
    } catch (error) {
      _log('Google Mobile Ads is not available: $error');
      return false;
    }
  }

  Future<bool> privacyOptionsRequired() async {
    await initialize();
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (error) {
      _log('Could not read privacy options status: $error');
      return false;
    }
  }

  Future<bool> showPrivacyOptionsForm() async {
    await initialize();
    try {
      FormError? formError;
      await ConsentForm.showPrivacyOptionsForm((error) {
        formError = error;
      });
      if (formError != null) {
        throw StateError(
          'Privacy form error ${formError!.errorCode}: ${formError!.message}',
        );
      }
      return await _canRequestAdsAndInitializeSdk();
    } catch (error) {
      _log('Could not show privacy options: $error');
      rethrow;
    }
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[AdMob] $message');
  }
}

enum RewardedHintAdState {
  idle,
  loading,
  ready,
  showing,
  rewardEarned,
  dismissed,
  hintUnlocked,
  failed,
}

enum RewardedHintAdOutcome {
  rewarded,
  closedWithoutReward,
  unavailable,
  canceled,
  failed,
}

abstract interface class RewardedHintAdGateway {
  bool get isConfigured;

  Future<void> preload();

  Future<RewardedHintAdOutcome> showRewardedAd({
    required String quizSessionId,
    required String questionId,
    required bool Function() isRequestActive,
  });
}

class RewardedAdRewardGate {
  RewardedAdRewardGate({
    this.callbackGracePeriod = const Duration(milliseconds: 700),
  });

  final Duration callbackGracePeriod;
  final Completer<RewardedHintAdOutcome> _completer =
      Completer<RewardedHintAdOutcome>();
  Timer? _dismissalTimer;
  bool _rewardEarned = false;
  bool _dismissed = false;

  bool get rewardEarned => _rewardEarned;
  bool get outcomeIsComplete => _completer.isCompleted;
  Future<RewardedHintAdOutcome> get outcome => _completer.future;

  void markRewardEarned() {
    if (_completer.isCompleted) return;
    _rewardEarned = true;
    if (_dismissed) _complete(RewardedHintAdOutcome.rewarded);
  }

  void markDismissed() {
    if (_completer.isCompleted || _dismissed) return;
    _dismissed = true;
    if (_rewardEarned) {
      _complete(RewardedHintAdOutcome.rewarded);
    } else {
      _dismissalTimer = Timer(
        callbackGracePeriod,
        () => _complete(RewardedHintAdOutcome.closedWithoutReward),
      );
    }
  }

  void markFailed() => _complete(RewardedHintAdOutcome.failed);

  void _complete(RewardedHintAdOutcome result) {
    if (_completer.isCompleted) return;
    _dismissalTimer?.cancel();
    _completer.complete(result);
  }
}

class RewardedHintAdManager implements RewardedHintAdGateway {
  RewardedHintAdManager._();

  static final RewardedHintAdManager instance = RewardedHintAdManager._();

  RewardedAd? _ad;
  Future<RewardedAd?>? _loading;
  Timer? _retryTimer;
  DateTime? _loadedAt;
  RewardedHintAdState _state = RewardedHintAdState.idle;
  int _loadFailures = 0;
  bool _isShowing = false;

  RewardedHintAdState get state => _state;
  @override
  bool get isConfigured => AdMobConfiguration.rewardedHintAdUnitId != null;

  @override
  Future<void> preload() async {
    final adUnitId = AdMobConfiguration.rewardedHintAdUnitId;
    if (adUnitId == null) {
      _state = RewardedHintAdState.failed;
      return;
    }
    if (_ad != null || _loading != null || _isShowing) return;
    if (_retryTimer?.isActive ?? false) return;
    if (!await AdMobConsentManager.instance.canRequestAds()) {
      _state = RewardedHintAdState.failed;
      return;
    }
    await _loadAd(adUnitId);
  }

  @override
  Future<RewardedHintAdOutcome> showRewardedAd({
    required String quizSessionId,
    required String questionId,
    required bool Function() isRequestActive,
  }) async {
    if (_isShowing || !isRequestActive()) {
      return _isShowing
          ? RewardedHintAdOutcome.unavailable
          : RewardedHintAdOutcome.canceled;
    }
    final allowed = await AdMobConsentManager.instance.canRequestAds().timeout(
      const Duration(seconds: 8),
      onTimeout: () => false,
    );
    if (!isRequestActive()) return RewardedHintAdOutcome.canceled;
    if (!allowed) {
      _state = RewardedHintAdState.failed;
      return RewardedHintAdOutcome.unavailable;
    }

    final adUnitId = AdMobConfiguration.rewardedHintAdUnitId;
    if (adUnitId == null) {
      _state = RewardedHintAdState.failed;
      return RewardedHintAdOutcome.unavailable;
    }

    if (_ad != null &&
        _loadedAt != null &&
        DateTime.now().difference(_loadedAt!) >= const Duration(hours: 1)) {
      final expiredAd = _ad!;
      _ad = null;
      _loadedAt = null;
      await expiredAd.dispose();
    }

    final ad = _ad ?? await _loadAd(adUnitId);
    if (ad == null) return RewardedHintAdOutcome.unavailable;
    if (!isRequestActive()) return RewardedHintAdOutcome.canceled;
    if (_isShowing || !identical(_ad, ad)) {
      return RewardedHintAdOutcome.unavailable;
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _ad = null;
    _loadedAt = null;
    _isShowing = true;
    _state = RewardedHintAdState.showing;
    final gate = RewardedAdRewardGate();
    var adDisposed = false;

    void disposeAd() {
      if (adDisposed) return;
      adDisposed = true;
      unawaited(ad.dispose());
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (dismissedAd) {
        disposeAd();
        _state = gate.rewardEarned
            ? RewardedHintAdState.hintUnlocked
            : RewardedHintAdState.dismissed;
        gate.markDismissed();
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        disposeAd();
        _state = RewardedHintAdState.failed;
        _log(
          'Rewarded ad failed to show for $quizSessionId/$questionId: '
          '${error.code} ${error.message}',
        );
        gate.markFailed();
      },
    );

    try {
      await ad
          .show(
            onUserEarnedReward: (_, reward) {
              if (gate.outcomeIsComplete) return;
              _state = RewardedHintAdState.rewardEarned;
              _log(
                'Reward earned for $quizSessionId/$questionId: '
                '${reward.amount} ${reward.type}',
              );
              gate.markRewardEarned();
            },
          )
          .timeout(const Duration(seconds: 10));
    } catch (error) {
      disposeAd();
      _state = RewardedHintAdState.failed;
      _log('Rewarded ad show failed: $error');
      gate.markFailed();
    }

    final outcome = await gate.outcome.timeout(
      const Duration(minutes: 5),
      onTimeout: () {
        disposeAd();
        gate.markFailed();
        return RewardedHintAdOutcome.failed;
      },
    );
    _isShowing = false;

    switch (outcome) {
      case RewardedHintAdOutcome.rewarded:
        _state = RewardedHintAdState.hintUnlocked;
        _schedulePreload();
      case RewardedHintAdOutcome.closedWithoutReward:
        _state = RewardedHintAdState.dismissed;
        _schedulePreload();
      case RewardedHintAdOutcome.failed:
        _state = RewardedHintAdState.failed;
        _loadFailures++;
        _scheduleRetry();
      case RewardedHintAdOutcome.unavailable:
      case RewardedHintAdOutcome.canceled:
        break;
    }
    return outcome;
  }

  Future<RewardedAd?> _loadAd(String adUnitId) {
    final existing = _ad;
    if (existing != null) return Future.value(existing);
    final loading = _loading;
    if (loading != null) return loading;

    _retryTimer?.cancel();
    _retryTimer = null;
    _state = RewardedHintAdState.loading;
    final completer = Completer<RewardedAd?>();
    _loading = completer.future;

    void failLoad(String message) {
      if (completer.isCompleted) return;
      _state = RewardedHintAdState.failed;
      _loadFailures++;
      _log(message);
      completer.complete(null);
      _loading = null;
      _scheduleRetry();
    }

    final loadTimeout = Timer(
      const Duration(seconds: 10),
      () => failLoad('Rewarded ad loading timed out.'),
    );
    unawaited(completer.future.then<void>((_) => loadTimeout.cancel()));

    try {
      unawaited(
        RewardedAd.load(
          adUnitId: adUnitId,
          request: const AdRequest(),
          rewardedAdLoadCallback: RewardedAdLoadCallback(
            onAdLoaded: (ad) {
              if (completer.isCompleted) {
                unawaited(ad.dispose());
                return;
              }
              _ad = ad;
              _loadedAt = DateTime.now();
              _loadFailures = 0;
              _state = RewardedHintAdState.ready;
              completer.complete(ad);
              _loading = null;
            },
            onAdFailedToLoad: (error) {
              failLoad(
                'Rewarded ad failed to load (${error.code}): ${error.message}',
              );
            },
          ),
        ).catchError((Object error) {
          failLoad('Rewarded ad load request failed: $error');
        }),
      );
    } catch (error) {
      failLoad('Rewarded ad load request failed: $error');
    }

    return completer.future;
  }

  void _schedulePreload() {
    Timer.run(() => unawaited(preload()));
  }

  void _scheduleRetry() {
    if (_retryTimer?.isActive ?? false) return;
    final exponent = math.min(_loadFailures - 1, 5);
    final seconds = math.min(60, 1 << math.max(0, exponent));
    _retryTimer = Timer(Duration(seconds: seconds), () {
      _retryTimer = null;
      unawaited(preload());
    });
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[RewardedHintAd] $message');
  }
}
