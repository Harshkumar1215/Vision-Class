import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';

import 'package:shared_preferences/shared_preferences.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.isOnboarding = false});

  final bool isOnboarding;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _local = LocalLearningStore();
  final _name = TextEditingController();
  final _school = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  int? _selectedClass;
  int? _initialClass;
  late Future<Map<String, dynamic>> _profile = _loadProfile();

  Future<Map<String, dynamic>> _loadProfile() async {
    final profile = await _local.loadCachedAccountProfile();
    return profile ?? <String, dynamic>{};
  }

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2 || _selectedClass == null) {
      showVisionMessage(
        context,
        const SnackBar(content: Text('Enter your name and select a class.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final profile = <String, dynamic>{
        'displayName': _name.text.trim(),
        'schoolName': _school.text.trim(),
        'selectedClass': _selectedClass!,
        'accountStatus': 'active',
        'email': '',
      };
      await _local.cacheAccountProfile(profile);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('selected_class', _selectedClass!);
      await prefs.setBool('class_selected', true);
      if (!mounted) return;
      if (widget.isOnboarding) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      } else {
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        showVisionMessage(
          context,
          const SnackBar(
            content: Text('Profile could not be saved. Try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: !widget.isOnboarding,
      title: Text(
        widget.isOnboarding ? 'Complete Your Profile' : 'Edit Profile',
      ),
    ),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(() => _profile = _loadProfile()),
              child: const Text('Could not load profile. Retry'),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!_loaded) {
          _name.text = snapshot.data!['displayName'] as String? ?? '';
          _school.text = snapshot.data!['schoolName'] as String? ?? '';
          _selectedClass =
              snapshot.data!['selectedClass'] as int? ?? 10;
          _initialClass = _selectedClass;
          _loaded = true;
        }
        final email = snapshot.data!['email'] as String? ?? '';

        return ListView(
          padding: const EdgeInsets.all(VisionSpacing.screen),
          children: [
            Center(
              child: Stack(
                children: [
                  const CircleAvatar(
                    radius: 46,
                    backgroundColor: VisionColors.royalBlue,
                    child: Icon(
                      Icons.person,
                      size: 54,
                      color: VisionColors.white,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: VisionColors.goldenYellow,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: VisionColors.deepNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: VisionSpacing.section),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                hintText: 'Rahul Kumar',
                prefixIcon: Icon(Icons.person_outlined),
              ),
            ),
            const SizedBox(height: VisionSpacing.item),
            DropdownButtonFormField<int>(
              initialValue: _selectedClass,
              decoration: InputDecoration(
                labelText: 'Academic Class',
                prefixIcon: const Icon(Icons.class_outlined),
                helperText: _initialClass == null
                    ? 'Your dashboard and study content follow this class.'
                    : 'Your registered class is locked.',
              ),
              items: const [
                DropdownMenuItem(value: 8, child: Text('Class 8')),
                DropdownMenuItem(value: 9, child: Text('Class 9')),
                DropdownMenuItem(value: 10, child: Text('Class 10')),
              ],
              onChanged: _saving || _initialClass != null
                  ? null
                  : (value) => setState(() => _selectedClass = value),
            ),
            const SizedBox(height: VisionSpacing.item),
            TextFormField(
              controller: _school,
              decoration: const InputDecoration(
                labelText: 'School Name (Optional)',
                hintText: 'Zila High School, Patna',
                prefixIcon: Icon(Icons.school_outlined),
              ),
            ),
            const SizedBox(height: VisionSpacing.item),
            TextFormField(
              initialValue: email,
              readOnly: true,
              enabled: false,
              decoration: const InputDecoration(
                labelText: 'Email Address (Read-only)',
                prefixIcon: Icon(Icons.email_outlined),
                helperText: 'Email address cannot be changed directly.',
              ),
            ),
            const SizedBox(height: VisionSpacing.section),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? 'Saving...'
                    : widget.isOnboarding
                    ? 'Save & Continue'
                    : 'Save Profile Changes',
              ),
            ),
          ],
        );
      },
    ),
  );
}
