import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        children: [
          _buildSectionHeader('Account Settings'),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('修改密碼 (Change Password)'),
            onTap: () => _showChangePasswordDialog(context, ref),
          ),
          _buildSectionHeader('Notification Settings'),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('行程/航班提醒 (Itinerary/Flight Alerts)'),
            subtitle: const Text('30min / 1hr / Off'),
            trailing: DropdownButton<int>(
              value: settings.notificationWindow,
              items: const [
                DropdownMenuItem(value: 30, child: Text('30min')),
                DropdownMenuItem(value: 60, child: Text('1hr')),
                DropdownMenuItem(value: 0, child: Text('Off')),
              ],
              onChanged: (val) {
                if (val != null) {
                  ref
                      .read(settingsProvider.notifier)
                      .setNotificationWindow(val);
                }
              },
            ),
          ),
          _buildSectionHeader('Privacy Settings'),
          SwitchListTile(
            title: const Text('Hide passport info'),
            value: settings.hidePassportInfo,
            onChanged: (val) {
              ref.read(settingsProvider.notifier).setHidePassportInfo(val);
            },
          ),
          SwitchListTile(
            title: const Text('Hide expenses from members'),
            value: settings.hideExpenseAmount,
            onChanged: (val) {
              ref.read(settingsProvider.notifier).setHideExpenseAmount(val);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final oldPwdCtrl = TextEditingController();
    final newPwdCtrl = TextEditingController();
    final confirmPwdCtrl = TextEditingController();
    bool isLoading = false;

    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('修改密碼'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: '目前密碼'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: '新密碼'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmPwdCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: '確認新密碼'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (newPwdCtrl.text != confirmPwdCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('新密碼兩次輸入不一致')),
                        );
                        return;
                      }

                      setState(() => isLoading = true);
                      final error = await ref
                          .read(authProvider.notifier)
                          .updatePassword(oldPwdCtrl.text, newPwdCtrl.text);

                      if (context.mounted) {
                        setState(() => isLoading = false);
                        if (error != null) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(error)));
                        } else {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('密碼修改成功！')),
                          );
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('確認修改'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
