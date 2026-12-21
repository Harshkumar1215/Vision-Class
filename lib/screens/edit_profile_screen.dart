import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_spacing.dart';
import '../services/realtime_data_service.dart';
import '../services/local_learning_store.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _service = RealtimeDataService();
  final _local = LocalLearningStore();
  final _name = TextEditingController();
  final _school = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) return;
    setState(() => _saving = true);
    await _service.updateProfile(
      displayName: _name.text,
      schoolName: _school.text,
    );
    final profile = await _service.loadProfile();
    await _local.cacheAccountProfile(profile);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit Profile')),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _service.loadProfile(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!_loaded) {
          _name.text = snapshot.data!['displayName'] as String? ?? '';
          _school.text = snapshot.data!['schoolName'] as String? ?? '';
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
              child: Text(_saving ? 'Saving...' : 'Save Profile Changes'),
            ),
          ],
        );
      },
    ),
  );
}
