import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/theme_controller.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _service = LocalLearningStore();
  Map<String, dynamic>? _values;
  static Future<void>? _pendingSave;
  bool _updatingData = false;
  bool _loadFailed = false;
  int? _selectedClass;
  int? _storageBytes;
  int _storageRequest = 0;
  bool _storageFailed = false;
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    _load();
    unawaited(_loadStorage());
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
      await _pendingSave;
      final values = await _service.loadSettings();
      if (!mounted) return;
      VisionThemeController.instance.applyPreferences(values);
      setState(() {
        _values = values;
        _loadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _loadStorage() async {
    final request = ++_storageRequest;
    setState(() => _storageFailed = false);
    try {
      final grade = await _service.loadSelectedClass();
      if (!mounted || request != _storageRequest) return;
      setState(() => _selectedClass = grade);
      final bytes = await _service.storageBytes(grade);
      if (mounted && request == _storageRequest) {
        setState(() => _storageBytes = bytes);
      }
    } catch (_) {
      if (mounted && request == _storageRequest) {
        setState(() => _storageFailed = true);
      }
    }
  }

  void _save() {
    final preferences = Map<String, dynamic>.of(_values!);
    final previous = _pendingSave;
    late final Future<void> save;
    save = Future<void>.microtask(() async {
      try {
        await previous;
        await _service.saveSettings(preferences);
      } catch (_) {
        if (!mounted) return;
        showVisionMessage(
          context,
          SnackBar(
            content: const Text('Settings could not be saved.'),
            action: SnackBarAction(label: 'Retry', onPressed: _save),
          ),
        );
      } finally {
        if (identical(_pendingSave, save)) _pendingSave = null;
      }
    });
    _pendingSave = save;
  }

  void _message(String message) {
    if (mounted) {
      showVisionMessage(context, SnackBar(content: Text(message)));
    }
  }

  void _set(String key, Object value) {
    setState(() => _values![key] = value);
    VisionThemeController.instance.applyPreferences(_values!);
    _save();
  }

  Future<void> _clearLocalRecord(String record, String label) async {
    final classNumber = _selectedClass;
    if (classNumber == null || _updatingData) return;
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
    final classNumber = _selectedClass;
    if (classNumber == null || _updatingData) return;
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
    if (!mounted || _updatingData) return;
    setState(() => _updatingData = true);
    try {
      await change();
      if (mounted) await _loadStorage();
      _message('Local learning data updated.');
    } catch (_) {
      _message('Could not update local learning data. Try again.');
    } finally {
      if (mounted) setState(() => _updatingData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final values = _values;
    final canEditData = _selectedClass != null && !_updatingData;
    final storageBytes = _storageBytes;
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
                InlineBannerAd(
                  key: const ValueKey('application-settings-banner-top'),
                  adUnitId: AdMobConfiguration
                      .activeApplicationSettingsBannerAdUnitId,
                ),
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
                        onChanged: (value) => _set('theme', value ?? 'system'),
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
                        title: const Text('Haptic Vibration'),
                        subtitle: const Text(
                          'Vibrate when selecting answers and using hints',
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
                InlineNativeAd(
                  key: const ValueKey('application-settings-native-ad'),
                  adUnitId: AdMobConfiguration
                      .activeApplicationSettingsNativeAdUnitId,
                ),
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
                          _storageFailed
                              ? 'Could not read storage. Tap to retry.'
                              : storageBytes == null
                              ? 'Calculating…'
                              : '${(storageBytes / 1024).toStringAsFixed(1)} KB · Stored on this device',
                        ),
                        onTap: _storageFailed ? _loadStorage : null,
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.history_outlined),
                        title: const Text('Clear Practice History'),
                        onTap: canEditData
                            ? () => _clearLocalRecord(
                                'practice_history',
                                'practice history',
                              )
                            : null,
                      ),
                      ListTile(
                        leading: const Icon(Icons.bookmark_remove_outlined),
                        title: const Text('Clear Bookmarks'),
                        onTap: canEditData
                            ? () => _clearLocalRecord('bookmarks', 'bookmarks')
                            : null,
                      ),
                      ListTile(
                        leading: const Icon(Icons.restart_alt_rounded),
                        title: const Text('Reset Practice Progress'),
                        onTap: canEditData
                            ? () => _clearLocalRecord(
                                'progress',
                                'practice progress',
                              )
                            : null,
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete_sweep_outlined),
                        title: const Text('Clear Mistake Records'),
                        onTap: canEditData
                            ? () => _clearLocalRecord(
                                'mistakes',
                                'mistake records',
                              )
                            : null,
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
                        onTap: canEditData ? _resetLocalData : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VisionSpacing.section),
                InlineBannerAd(
                  key: const ValueKey('application-settings-banner-bottom'),
                  adUnitId: AdMobConfiguration
                      .activeApplicationSettingsBannerAdUnitId,
                ),
                const SizedBox(height: VisionSpacing.section),
              ],
            ),
    );
  }
}
