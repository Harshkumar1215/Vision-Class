import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/vision_spacing.dart';
import '../services/rewarded_hint_ad_manager.dart';

class SettingsAdPlacements extends StatelessWidget {
  const SettingsAdPlacements({
    super.key,
    required this.bannerAdUnitId,
    required this.nativeAdUnitId,
  });

  final String bannerAdUnitId;
  final String nativeAdUnitId;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(height: VisionSpacing.section),
      InlineBannerAd(
        key: ValueKey('settings-banner-top'),
        adUnitId: bannerAdUnitId,
      ),
      SizedBox(height: VisionSpacing.section),
      InlineNativeAd(
        key: ValueKey('settings-native-ad'),
        adUnitId: nativeAdUnitId,
      ),
      SizedBox(height: VisionSpacing.section),
      InlineBannerAd(
        key: ValueKey('settings-banner-bottom'),
        adUnitId: bannerAdUnitId,
      ),
    ],
  );
}

class InlineBannerAd extends StatefulWidget {
  const InlineBannerAd({
    super.key,
    required this.adUnitId,
    this.margin = EdgeInsets.zero,
  });

  final String adUnitId;
  final EdgeInsets margin;

  @override
  State<InlineBannerAd> createState() => _InlineBannerAdState();
}

class _InlineBannerAdState extends State<InlineBannerAd> {
  BannerAd? _bannerAd;
  AdSize? _adSize;
  double? _lastWidth;
  int _loadGeneration = 0;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width - 2 * VisionSpacing.screen;
    if (width > 0 && width != _lastWidth) {
      _lastWidth = width;
      unawaited(_loadBanner(width.truncate()));
    }
  }

  Future<void> _loadBanner(int width) async {
    final generation = ++_loadGeneration;
    final oldAd = _bannerAd;
    _bannerAd = null;
    _adSize = null;
    _loaded = false;
    if (oldAd != null) unawaited(oldAd.dispose());

    final canRequestAds = await AdMobConsentManager.instance.canRequestAds();
    if (!mounted || generation != _loadGeneration || !canRequestAds) return;

    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || generation != _loadGeneration) return;
    if (size == null) {
      debugPrint('Could not determine the banner ad size.');
      return;
    }

    late final BannerAd banner;
    banner = BannerAd(
      adUnitId: widget.adUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted || generation != _loadGeneration) {
            unawaited(banner.dispose());
            return;
          }
          setState(() {
            _bannerAd = banner;
            _adSize = size;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner ad failed to load: $error');
          unawaited(ad.dispose());
          if (mounted && generation == _loadGeneration) {
            setState(() {
              _bannerAd = null;
              _adSize = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    _bannerAd = banner;
    _adSize = size;
    try {
      await banner.load();
    } catch (error) {
      debugPrint('Banner ad request failed: $error');
      await banner.dispose();
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _bannerAd = null;
          _adSize = null;
          _loaded = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    final ad = _bannerAd;
    if (ad != null) unawaited(ad.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _bannerAd;
    final size = _adSize;
    if (!_loaded || banner == null || size == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: widget.margin,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AdvertisementLabel(),
          Center(
            child: SizedBox(
              width: size.width.toDouble(),
              height: size.height.toDouble(),
              child: AdWidget(ad: banner),
            ),
          ),
        ],
      ),
    );
  }
}

class InlineNativeAd extends StatefulWidget {
  const InlineNativeAd({
    super.key,
    required this.adUnitId,
    this.margin = EdgeInsets.zero,
  });

  final String adUnitId;
  final EdgeInsets margin;

  @override
  State<InlineNativeAd> createState() => _InlineNativeAdState();
}

class _InlineNativeAdState extends State<InlineNativeAd> {
  NativeAd? _nativeAd;
  bool _loaded = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadNativeAd());
  }

  Future<void> _loadNativeAd() async {
    final generation = ++_loadGeneration;
    final canRequestAds = await AdMobConsentManager.instance.canRequestAds();
    if (!mounted || generation != _loadGeneration || !canRequestAds) return;

    final colors = Theme.of(context).colorScheme;
    late final NativeAd ad;
    ad = NativeAd(
      adUnitId: widget.adUnitId,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: colors.surfaceContainerLow,
        cornerRadius: 16,
        primaryTextStyle: NativeTemplateTextStyle(
          textColor: colors.onSurface,
          style: NativeTemplateFontStyle.bold,
          size: 15,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: colors.onSurfaceVariant,
          style: NativeTemplateFontStyle.normal,
          size: 12,
        ),
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: colors.onPrimary,
          backgroundColor: colors.primary,
          style: NativeTemplateFontStyle.bold,
          size: 13,
        ),
      ),
      listener: NativeAdListener(
        onAdLoaded: (loadedAd) {
          if (!mounted || generation != _loadGeneration) {
            unawaited(loadedAd.dispose());
            return;
          }
          setState(() {
            _nativeAd = ad;
            _loaded = true;
          });
        },
        onAdFailedToLoad: (failedAd, error) {
          debugPrint('Native ad failed to load: $error');
          unawaited(failedAd.dispose());
          if (mounted && generation == _loadGeneration) {
            setState(() {
              _nativeAd = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    _nativeAd = ad;
    try {
      await ad.load();
    } catch (error) {
      debugPrint('Native ad request failed: $error');
      await ad.dispose();
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _nativeAd = null;
          _loaded = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    final ad = _nativeAd;
    if (ad != null) unawaited(ad.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _nativeAd;
    if (!_loaded || ad == null) return const SizedBox.shrink();

    return Padding(
      padding: widget.margin,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AdvertisementLabel(),
          SizedBox(
            width: double.infinity,
            height: 120,
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }
}

class _AdvertisementLabel extends StatelessWidget {
  const _AdvertisementLabel();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(bottom: VisionSpacing.tiny),
      child: Text(
        'Advertisement',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}
