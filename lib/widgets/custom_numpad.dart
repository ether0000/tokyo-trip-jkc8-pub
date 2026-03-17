import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CustomNumPad extends StatelessWidget {
  final Function(String) onNumberTap;
  final VoidCallback onBackspaceTap;
  final VoidCallback onSubmit;
  final double? exchangeRate;

  const CustomNumPad({
    Key? key,
    required this.onNumberTap,
    required this.onBackspaceTap,
    required this.onSubmit,
    this.exchangeRate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x30000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── 拖曳把手 ──
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // ── 匯率標題 ──
          if (exchangeRate != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withOpacity(0.08),
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                '✦  1 JPY ≈ ${exchangeRate!.toStringAsFixed(4)} TWD  ✦',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),

          // ── 數字格線 ──
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _buildBtn('1'),
              _buildBtn('2'),
              _buildBtn('3'),
              _buildBtn('4'),
              _buildBtn('5'),
              _buildBtn('6'),
              _buildBtn('7'),
              _buildBtn('8'),
              _buildBtn('9'),
              _buildBtn('.'),
              _buildBtn('0'),
              _buildBackspace(),
            ],
          ),
          const SizedBox(height: 12),

          // ── 確定按鈕 ──
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              onPressed: onSubmit,
              child: const Text(
                '✓  確定 / 結算',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBtn(String label) {
    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => onNumberTap(label),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspace() {
    return Material(
      color: AppColors.accent.withOpacity(0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onBackspaceTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: const Icon(
            Icons.backspace_outlined,
            color: AppColors.accent,
            size: 22,
          ),
        ),
      ),
    );
  }
}
