import 'package:material_ui/material_ui.dart';

import '../design_system/theme_controller.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _service = LocalLearningStore();
  Map<String, dynamic>? _values;
  bool _saving = false;
  int? _registeredClass;
  int _storageBytes = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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
        _registeredClass = registeredClass;
        _storageBytes = bytes;
      });
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await _service.saveSettings(_values!);
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully.')),
      );
    }
  }

  void _set(String key, Object value) => setState(() => _values![key] = value);

  void _setTheme(String value) {
    _set('theme', value);
    VisionThemeController.instance.setTheme(value);
  }

  Future<void> _clearLocalRecord(String record, String label) async {
    final classNumber = _registeredClass;
    if (classNumber == null) return;
    final confirmed = await showDialog<bool>(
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
    await _service.clearRecord(classNumber, record);
    await _load();
  }

  Future<void> _resetLocalData() async {
    final classNumber = _registeredClass;
    if (classNumber == null) return;
    final confirmed = await showDialog<bool>(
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
    await _service.resetLearningData(classNumber);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final values = _values;
    return Scaffold(
      appBar: AppBar(title: const Text('Application Settings')),
      body: values == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(VisionSpacing.screen),
              children: [
                const VisionSectionTitle('Appearance & Language'),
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
                      const SizedBox(height: VisionSpacing.item),
                      DropdownButtonFormField<String>(
                        initialValue:
                            ['english', 'hindi'].contains(values['language'])
                            ? values['language'] as String
                            : 'english',
                        decoration: const InputDecoration(
                          labelText: 'Interface Language',
                          prefixIcon: Icon(Icons.translate_outlined),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'english',
                            child: Text('English'),
                          ),
                          DropdownMenuItem(
                            value: 'hindi',
                            child: Text('Hindi (हिंदी)'),
                          ),
                        ],
                        onChanged: (value) =>
                            _set('language', value ?? 'english'),
                      ),
                    ],
                  ),
                ),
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
                const VisionSectionTitle('Notifications'),
                const SizedBox(height: VisionSpacing.item),
                VisionCard(
                  child: SwitchListTile(
                    title: const Text('Learning Reminders'),
                    subtitle: const Text(
                      'Receive daily practice notifications',
                    ),
                    secondary: const Icon(Icons.notifications_active_outlined),
                    value: values['reminders'] as bool? ?? false,
                    onChanged: (value) => _set('reminders', value),
                  ),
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
                const VisionSectionTitle('About Application'),
                const SizedBox(height: VisionSpacing.item),
                const VisionCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.info_outline,
                          color: VisionColors.royalBlue,
                        ),
                        title: Text('Vision Class'),
                        subtitle: Text('Version 1.0.0+1 · Bihar Board Edition'),
                      ),
                      Divider(),
                      ListTile(
                        leading: Icon(
                          Icons.storage_outlined,
                          color: VisionColors.royalBlue,
                        ),
                        title: Text('Inbuilt Dart Question Engine'),
                        subtitle: Text('Local JSON · 100% Offline Practice'),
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
              ],
            ),
    );
  }
}
