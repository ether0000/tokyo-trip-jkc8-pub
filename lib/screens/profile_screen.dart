import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _showPassport = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passportNameCtrl;
  late TextEditingController _passportNumCtrl;
  late TextEditingController _passportExpiryCtrl;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    final settings = ref.read(settingsProvider); // Read settings here
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _emailCtrl = TextEditingController(
      text: '${user?.id ?? ''}@tokyo.app',
    ); // Mock email
    _passportNameCtrl = TextEditingController(text: user?.passportName ?? '');
    _passportNumCtrl = TextEditingController(text: user?.passportNumber ?? '');
    _passportExpiryCtrl = TextEditingController(
      text: user?.passportExpiry ?? '',
    );
    _showPassport = !settings.hidePassportInfo; // Initialize based on setting
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passportNameCtrl.dispose();
    _passportNumCtrl.dispose();
    _passportExpiryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(User user) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      await ref.read(authProvider.notifier).updateProfile(user, bytes);
    }
  }

  void _saveProfile(User user) {
    final updatedUser = user.copyWith(
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      passportName: _passportNameCtrl.text,
      passportNumber: _passportNumCtrl.text,
      passportExpiry: _passportExpiryCtrl.text,
    );
    ref.read(authProvider.notifier).updateProfile(updatedUser);
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile Updated!')));
  }

  @override
  @override
  Widget build(BuildContext context) {
    ref.listen<User?>(authProvider, (previous, next) {
      if (next != null && !_isEditing) {
        _nameCtrl.text = next.name;
        _phoneCtrl.text = next.phone ?? '';
        _passportNameCtrl.text = next.passportName ?? '';
        _passportNumCtrl.text = next.passportNumber ?? '';
        _passportExpiryCtrl.text = next.passportExpiry ?? '';
      }
    });

    final user = ref.watch(authProvider);
    if (user == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('個人資料'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveProfile(user);
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: GestureDetector(
              onTap: _isEditing ? () => _pickImage(user) : null,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.secondaryLight,
                    backgroundImage:
                        user.avatarUrl != null &&
                            user.avatarUrl!.startsWith('http')
                        ? NetworkImage(user.avatarUrl!)
                        : null,
                    onBackgroundImageError:
                        (user.avatarUrl != null &&
                            user.avatarUrl!.startsWith('http'))
                        ? (exception, stackTrace) =>
                              print('Avatar error: $exception')
                        : null,
                    child:
                        (user.avatarUrl == null ||
                            user.avatarUrl!.isEmpty ||
                            !user.avatarUrl!.startsWith('http'))
                        ? Text(
                            user.name.substring(0, 1),
                            style: const TextStyle(fontSize: 40),
                          )
                        : null,
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildTextField('Name', _nameCtrl),
          _buildTextField('Phone', _phoneCtrl),
          _buildTextField(
            'Email',
            _emailCtrl,
            enabled: false,
          ), // Email usually non-editable directly
          const Divider(height: 48),
          const Text(
            'Passport Info',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTextField('Passport Name', _passportNameCtrl),
          _buildPassportNumberField(ref),
          _buildTextField('Passport Expiry', _passportExpiryCtrl),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: _isEditing
          ? TextField(
              controller: controller,
              enabled: enabled,
              decoration: InputDecoration(labelText: label),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textMuted)),
                Text(
                  controller.text.isEmpty ? 'Not set' : controller.text,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
    );
  }

  Widget _buildPassportNumberField(WidgetRef ref) {
    final value = _passportNumCtrl.text;
    final hidePassportInfo = ref.watch(settingsProvider).hidePassportInfo;

    // If setting is off, always show it. If setting is on, require _showPassport to be true to uncover it.
    final displayValue = (!hidePassportInfo || _showPassport || value.isEmpty)
        ? (value.isEmpty ? 'Not set' : value)
        : '****${value.length > 4 ? value.substring(value.length - 4) : ''}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: _isEditing
          ? TextField(
              controller: _passportNumCtrl,
              decoration: const InputDecoration(labelText: 'Passport Number'),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Passport Number',
                  style: TextStyle(color: AppColors.textMuted),
                ),
                Row(
                  children: [
                    Text(
                      displayValue,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    if (value.isNotEmpty && hidePassportInfo)
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showPassport = !_showPassport),
                        child: Icon(
                          _showPassport
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
