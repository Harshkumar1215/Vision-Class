import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/theme_controller.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';
import '../services/rewarded_hint_ad_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _service = LocalLearningStore();
  Map<String, dynamic>? _values;
  bool _saving = false;
  bool _loadFailed = false;
  int? _registeredClass;
  int _storageBytes = 0;
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    _load();
    unawaited(_loadPrivacyOptionsRequirement());
  }

  Future<void> _loadPrivacyOptionsRequirement() async {
    try {
      final required = await AdMobConsentManager.instance
          .privacyOptionsRequired();
      if (mounted) setState(() => _privacyOptionsRequired = required);
    } catch (error) {
      debugPrint('Could not load AdMob privacy options status: $error');
    }
  }

  Future<void> _showPrivacyOptions() async {
    try {
      await AdMobConsentManager.instance.showPrivacyOptionsForm();
      await _loadPrivacyOptionsRequirement();
    } catch (error) {
      debugPrint('Could not show AdMob privacy options: $error');
      _message('Privacy choices could not be opened. Try again later.');
    }
  }

  Future<void> _load() async {
    try {
      await _readSettings();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _readSettings() async {
    final values = await _service.loadSettings();
    VisionThemeController.instance.setTheme(
      values['theme'] as String? ?? 'system',
    );
    final profile = await _service.loadCachedAccountProfile();
    final registeredClass = profile?['selectedClass'] as int?;
    final bytes = registeredClass == null
        ? 0
        : await _service.storageBytes(registeredClass);
    if (mounted) {
      setState(() {
        _values = values;
        _loadFailed = false;
        _registeredClass = registeredClass;
        _storageBytes = bytes;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final preferences = Map<String, dynamic>.of(_values!);
    try {
      await _service.saveSettings(preferences);
      VisionThemeController.instance.applyPreferences(preferences);
      _message('Settings saved.');
    } catch (_) {
      _message('Settings could not be saved. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    if (mounted) {
      showVisionMessage(context, SnackBar(content: Text(message)));
    }
  }

  void _set(String key, Object value) => setState(() => _values![key] = value);

  void _setTheme(String value) {
    _set('theme', value);
  }

  Future<void> _clearLocalRecord(String record, String label) async {
    final classNumber = _registeredClass;
    if (classNumber == null) return;
    final confirmed = await showVisionDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Clear $label?'),
        content: const Text(
          'This local learning data is not backed up to Firebase and cannot be recovered.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _changeLocalData(() => _service.clearRecord(classNumber, record));
  }

  Future<void> _resetLocalData() async {
    final classNumber = _registeredClass;
    if (classNumber == null) return;
    final confirmed = await showVisionDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset all local learning data?'),
        content: const Text(
          'Progress, bookmarks, mistakes and practice history for this class will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _changeLocalData(() => _service.resetLearningData(classNumber));
  }

  Future<void> _changeLocalData(Future<void> Function() change) async {
    final grade = _registeredClass;
    if (!mounted || _saving || grade == null) return;
    setState(() => _saving = true);
    try {
      await change();
      final bytes = await _service.storageBytes(grade);
      if (mounted) setState(() => _storageBytes = bytes);
      _message('Local learning data updated.');
    } catch (_) {
      _message('Could not update local learning data. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = _values;
    return Scaffold(
      appBar: AppBar(title: const Text('Application Settings')),
      body: _loadFailed
          ? Center(
              child: TextButton(
                onPressed: _load,
                child: const Text('Could not load settings. Retry'),
              ),
            )
          : values == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(VisionSpacing.screen),
              children: [
                const SizedBox(height: VisionSpacing.section),
                const _SettingsBannerAd(key: ValueKey('settings-banner-top')),
                const SizedBox(height: VisionSpacing.section),
                const VisionSectionTitle('Appearance'),
                const SizedBox(height: VisionSpacing.item),
                VisionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue:
                            [
                              'light',
                              'dark',
                              'system',
                            ].contains(values['theme'])
                            ? values['theme'] as String
                            : 'system',
                        decoration: const InputDecoration(
                          labelText: 'Theme Mode',
                          prefixIcon: Icon(Icons.palette_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'light',
                            child: Text('Light Theme'),
                          ),
                          DropdownMenuItem(
                            value: 'dark',
                            child: Text('Dark Theme'),
                          ),
                          DropdownMenuItem(
                            value: 'system',
                            child: Text('System Default'),
                          ),
                        ],
                        onChanged: (value) => _setTheme(value ?? 'system'),
                      ),
                    ],
                  ),
                ),
                if (_privacyOptionsRequired) ...[
                  const SizedBox(height: VisionSpacing.section),
                  const VisionSectionTitle('Privacy'),
                  const SizedBox(height: VisionSpacing.item),
                  VisionCard(
                    child: ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy choices'),
                      subtitle: const Text(
                        'Review or change your advertising consent.',
                      ),
                      onTap: _showPrivacyOptions,
                    ),
                  ),
                ],
                const SizedBox(height: VisionSpacing.section),
                const VisionSectionTitle('Practice & Feedback'),
                const SizedBox(height: VisionSpacing.item),
                VisionCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Sound Effects'),
                        subtitle: const Text(
                          'Play sound on correct/incorrect answers',
                        ),
                        secondary: const Icon(Icons.volume_up_outlined),
                        value: values['sound'] as bool? ?? true,
                        onChanged: (value) => _set('sound', value),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Haptic Vibration'),
                        subtitle: const Text(
                          'Vibrate device on button presses',
                        ),
                        secondary: const Icon(Icons.vibration_outlined),
                        value: values['vibration'] as bool? ?? true,
                        onChanged: (value) => _set('vibration', value),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Reduced Motion'),
                        subtitle: const Text('Minimize UI animations'),
                        secondary: const Icon(Icons.motion_photos_off_outlined),
                        value: values['reducedMotion'] as bool? ?? false,
                        onChanged: (value) => _set('reducedMotion', value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VisionSpacing.section),
                const _SettingsNativeAd(key: ValueKey('settings-native-ad')),
                const SizedBox(height: VisionSpacing.section),
                const VisionSectionTitle('Local Learning Data'),
                const SizedBox(height: VisionSpacing.item),
                VisionCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.phone_android_outlined),
                        title: const Text('Device Storage Used'),
                        subtitle: Text(
                          '${(_storageBytes / 1024).toStringAsFixed(1)} KB · Not synced to Firebase',
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.history_outlined),
                        title: const Text('Clear Practice History'),
                        onTap: () => _clearLocalRecord(
                          'practice_history',
                          'practice history',
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.bookmark_remove_outlined),
                        title: const Text('Clear Bookmarks'),
                        onTap: () =>
                            _clearLocalRecord('bookmarks', 'bookmarks'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.restart_alt_rounded),
                        title: const Text('Reset Practice Progress'),
                        onTap: () =>
                            _clearLocalRecord('progress', 'practice progress'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete_sweep_outlined),
                        title: const Text('Clear Mistake Records'),
                        onTap: () =>
                            _clearLocalRecord('mistakes', 'mistake records'),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.delete_forever_outlined,
                          color: VisionColors.crimsonRed,
                        ),
                        title: const Text('Reset All Local Learning Data'),
                        subtitle: const Text(
                          'Data may also be lost if the app is uninstalled or phone data is cleared.',
                        ),
                        onTap: _resetLocalData,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VisionSpacing.section),
                ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving ? 'Saving...' : 'Save Settings Preferences',
                  ),
                ),
                const SizedBox(height: VisionSpacing.item),
                const SizedBox(height: VisionSpacing.section),
                const _SettingsBannerAd(
                  key: ValueKey('settings-banner-bottom'),
                ),
                const SizedBox(height: VisionSpacing.section),
              ],
            ),
    );
  }
}

class _SettingsBannerAd extends StatefulWidget {
  const _SettingsBannerAd({super.key});

  @override
  State<_SettingsBannerAd> createState() => _SettingsBannerAdState();
}

class _SettingsBannerAdState extends State<_SettingsBannerAd> {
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

  class _SettingsNativeAd extends StatefulWidget {
    const _SettingsNativeAd({super.key});

    @override
    State<_SettingsNativeAd> createState() => _SettingsNativeAdState();
  }

  class _SettingsNativeAdState extends State<_SettingsNativeAd> {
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
        adUnitId: AdMobConfiguration.activeSettingsNativeAdUnitId,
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
            debugPrint('Settings native ad failed to load: $error');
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
        debugPrint('Settings native ad request failed: $error');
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

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(bottom: VisionSpacing.tiny),
              child: Text(
                'Advertisement',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 120,
            child: AdWidget(ad: ad),
          ),
        ],
      );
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
      debugPrint('Could not determine the Settings banner ad size.');
      return;
    }

    late final BannerAd banner;
    banner = BannerAd(
      adUnitId: AdMobConfiguration.activeSettingsBannerAdUnitId,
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
          debugPrint('Settings banner ad failed to load: $error');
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
      debugPrint('Settings banner ad request failed: $error');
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: VisionSpacing.tiny),
            child: Text(
              'Advertisement',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            width: size.width.toDouble(),
            height: size.height.toDouble(),
            child: AdWidget(ad: banner),
          ),
        ),
      ],
    );
  }
}
