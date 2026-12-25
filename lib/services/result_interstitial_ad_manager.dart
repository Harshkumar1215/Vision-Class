import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'rewarded_hint_ad_manager.dart';

abstract class ResultInterstitialAdGateway {
  Future<void> preload();
  Future<void> show();
}

class ResultInterstitialAdManager implements ResultInterstitialAdGateway {
  ResultInterstitialAdManager._();

  static final ResultInterstitialAdManager instance =
      ResultInterstitialAdManager._();

  InterstitialAd? _ad;
  Future<InterstitialAd?>? _loading;
  DateTime? _loadedAt;
  bool _isShowing = false;

  @override
  Future<void> preload() async {
    if (_isShowing) return;
    await _discardExpiredAd();
    if (_ad != null || _loading != null) return;
    if (!await AdMobConsentManager.instance.canRequestAds()) return;
    await _loadAd();
  }

  @override
  Future<void> show() async {
    if (_isShowing) return;
    if (!await AdMobConsentManager.instance.canRequestAds()) return;
    await _discardExpiredAd();

    final ad = _ad ?? await _loadAd();
    if (ad == null) return;

    _ad = null;
    _loadedAt = null;
    _isShowing = true;
    final dismissed = Completer<void>();
    var adDisposed = false;

    void disposeAd() {
      if (adDisposed) return;
      adDisposed = true;
      unawaited(ad.dispose());
    }

    void finish() {
      _isShowing = false;
      if (!dismissed.isCompleted) dismissed.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback<InterstitialAd>(
      onAdDismissedFullScreenContent: (_) {
        disposeAd();
        finish();
        _schedulePreload();
      },
      onAdFailedToShowFullScreenContent: (_, error) {
        disposeAd();
        _log(
          'Result interstitial failed to show '
          '(${error.code}): ${error.message}',
        );
        finish();
      },
    );

    try {
      await ad.show();
    } catch (error) {
      disposeAd();
      _log('Result interstitial show request failed: $error');
      finish();
    }

    await dismissed.future.timeout(
      const Duration(minutes: 5),
      onTimeout: () {
        disposeAd();
        _log('Result interstitial dismissal timed out.');
        finish();
      },
    );
  }

  Future<void> _discardExpiredAd() async {
    final loadedAt = _loadedAt;
    final ad = _ad;
    if (ad == null ||
        loadedAt == null ||
        DateTime.now().difference(loadedAt) < const Duration(hours: 1)) {
      return;
    }

    _ad = null;
    _loadedAt = null;
    await ad.dispose();
  }

  Future<InterstitialAd?> _loadAd() {
    final existing = _ad;
    if (existing != null) return Future.value(existing);
    final loading = _loading;
    if (loading != null) return loading;

    final completer = Completer<InterstitialAd?>();
    _loading = completer.future;

    void failLoad(String message) {
      if (completer.isCompleted) return;
      _log(message);
      completer.complete(null);
      _loading = null;
    }

    try {
      unawaited(
        InterstitialAd.load(
          adUnitId: AdMobConfiguration.activeResultInterstitialAdUnitId,
          request: const AdRequest(),
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (ad) {
              if (completer.isCompleted) {
                unawaited(ad.dispose());
                return;
              }
              _ad = ad;
              _loadedAt = DateTime.now();
              completer.complete(ad);
              _loading = null;
            },
            onAdFailedToLoad: (error) {
              failLoad(
                'Result interstitial failed to load '
                '(${error.code}): ${error.message}',
              );
            },
          ),
        ).catchError((Object error) {
          failLoad('Result interstitial load request failed: $error');
        }),
      );
    } catch (error) {
      failLoad('Result interstitial load request failed: $error');
    }

    return completer.future;
  }

  void _schedulePreload() {
    Timer.run(() => unawaited(preload()));
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[AdMob] $message');
  }
}
