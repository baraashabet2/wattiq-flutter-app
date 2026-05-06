import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../providers/report_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saveHighQuality = true;
  bool _autoSend = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Center(child: Text('👤', style: TextStyle(fontSize: 34))),
                  ),
                  const SizedBox(height: 12),
                  const Text('محمد أحمد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  const Text('+970 59 000 0000', style: TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 18),
                  const Divider(color: AppColors.border),
                  _SettingRow(
                    title: 'اللغة',
                    trailing: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('العربية', style: TextStyle(color: AppColors.textMuted)),
                        Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                  _SettingRow(
                    title: 'حفظ الصور عاليًا',
                    trailing: Switch(
                      value: _saveHighQuality,
                      activeColor: AppColors.green,
                      onChanged: (value) => setState(() => _saveHighQuality = value),
                    ),
                  ),
                  _SettingRow(
                    title: 'الإرسال التلقائي',
                    trailing: Switch(
                      value: _autoSend,
                      activeColor: AppColors.green,
                      onChanged: (value) => setState(() => _autoSend = value),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: const Text(
                      'نسخ احتياطي\nآخر نسخة: اليوم 14:30',
                      style: TextStyle(color: Color(0xFF1B5B92), fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 88),
                  OutlinedButton(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('حذف كل البيانات؟'),
                          content: const Text('سيتم حذف جميع البلاغات المحفوظة على هذا الجهاز.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
                          ],
                        ),
                      );
                      if (confirmed == true && context.mounted) {
                        await Provider.of<ReportProvider>(context, listen: false).deleteAllReports();
                        if (context.mounted) Navigator.pop(context);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: const Text('حذف كل البيانات'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String title;
  final Widget trailing;

  const _SettingRow({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
          trailing,
        ],
      ),
    );
  }
}
