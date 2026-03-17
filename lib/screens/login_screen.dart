import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../repositories/mock_repository.dart';
import '../providers/auth_provider.dart';
import '../services/firestore_service.dart';
import '../providers/firestore_provider.dart';
import '../models/user_model.dart';
import 'main_layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscureText = true;

  Future<void> _handleLogin({bool quick = false}) async {
    if (quick) {
      _emailCtrl.text = 'jenny@tokyo.app';
      _pwdCtrl.text = 'Password123!';
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    final mockRepo = ref.read(mockRepositoryProvider);
    final email = _emailCtrl.text.trim();
    final pwd = _pwdCtrl.text;

    // 取得欲登入的使用者資訊
    final user = mockRepo.testUsers.firstWhere(
      (u) => u.id.toLowerCase() == email.split('@').first.toLowerCase(),
      orElse: () => mockRepo.testUsers.first,
    );

    // 從 Firestore 取得持久化的密碼（若無則使用預設值）
    final storedPwd =
        await ref.read(firestoreServiceProvider).getUserPassword(user.id) ??
        'Password123!';

    if (email.isNotEmpty && pwd == storedPwd) {
      ref.read(authProvider.notifier).login(user);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainLayoutScreen()),
      );
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('登入失敗，請確認帳號密碼')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Muted Logo Removal ──
                const Text(
                  'JKC8',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                    letterSpacing: 4,
                  ),
                ),
                const Text(
                  'JAPAN TRAVEL APP',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 40),
                _RetroSeparator(),
                const SizedBox(height: 32),

                // ── Email ──
                TextField(
                  controller: _emailCtrl,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Password ──
                TextField(
                  controller: _pwdCtrl,
                  enabled: !_isLoading,
                  obscureText: _obscureText,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureText
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscureText = !_obscureText),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ── 登入按鈕 ──
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => _handleLogin(),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: AppColors.surfaceCard,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text('出 發 ！', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 12),

                // ── Dev 快速登入 ──
                TextButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _handleLogin(quick: true),
                  icon: const Icon(Icons.developer_mode_rounded, size: 16),
                  label: const Text('Dev 快速登入 (Jenny)'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),

                const SizedBox(height: 16),
                const Text(
                  '2026 · Tokyo Trip · JKC8',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RetroSeparator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: AppColors.divider, thickness: 1.5),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(6),
          child: const Icon(
            Icons.flight_takeoff_rounded,
            size: 24,
            color: AppColors.secondary,
          ),
        ),
        const Expanded(
          child: Divider(color: AppColors.divider, thickness: 1.5),
        ),
      ],
    );
  }
}
