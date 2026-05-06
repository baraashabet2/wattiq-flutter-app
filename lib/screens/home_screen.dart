import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../models/report.dart';
import '../providers/report_provider.dart';
import '../widgets/offline_banner.dart';
import '../widgets/report_card.dart';
import 'report/step1_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<ReportProvider>(
          builder: (context, provider, _) {
            return RefreshIndicator(
              onRefresh: provider.loadReports,
              color: AppColors.primary,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const OfflineBanner(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Header(reports: provider.reports.length),
                        const SizedBox(height: 16),
                        _HeroAction(
                            onTap: () => _openNewReport(context, provider)),
                        const SizedBox(height: 20),
                        _StatsRow(reports: provider.reports),
                        const SizedBox(height: 20),
                        const Text('تقاريري السابقة',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 12),
                        if (provider.reports.isEmpty)
                          const _EmptyState()
                        else
                          ...provider.reports
                              .map((report) => ReportCard(report: report)),
                        const SizedBox(height: 92),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Consumer<ReportProvider>(
        builder: (context, provider, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: FloatingActionButton.extended(
              heroTag: 'new-report',
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              onPressed: () => _openNewReport(context, provider),
              label: const Text('بلاغ عن ضرر جديد +',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ),
      ),
    );
  }

  void _openNewReport(BuildContext context, ReportProvider provider) {
    provider.resetForm();
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const Step1Screen()));
  }
}

class _Header extends StatelessWidget {
  final int reports;

  const _Header({required this.reports});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('وثّق',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w900, height: 1)),
              const SizedBox(height: 4),
              Text('أهلاً محمد · $reports تقارير محفوظة',
                  style: const TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
        InkWell(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen())),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child:
                const Center(child: Text('👤', style: TextStyle(fontSize: 24))),
          ),
        ),
      ],
    );
  }
}

class _HeroAction extends StatelessWidget {
  final VoidCallback onTap;

  const _HeroAction({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        ),
        child: const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('بلّغ عن ضرر جديد',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                  SizedBox(height: 4),
                  Text('صوّر · حدد الموقع · أرسل التقرير',
                      style: TextStyle(
                          color: Color(0xFF8B3333),
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Icon(Icons.arrow_back_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final List<Report> reports;

  const _StatsRow({required this.reports});

  @override
  Widget build(BuildContext context) {
    final accepted = reports.where((r) => r.status == 'accepted').length;
    final review = reports.where((r) => r.status == 'review').length;

    return Row(
      children: [
        Expanded(
            child: _StatBox(
                label: 'تقارير',
                value: reports.length.toString(),
                color: AppColors.cardElevated)),
        const SizedBox(width: 10),
        Expanded(
            child: _StatBox(
                label: 'مقبول',
                value: accepted.toString(),
                color: AppColors.greenLight,
                textColor: AppColors.green)),
        const SizedBox(width: 10),
        Expanded(
            child: _StatBox(
                label: 'مراجعة',
                value: review.toString(),
                color: AppColors.amberLight,
                textColor: AppColors.amber)),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color? textColor;

  const _StatBox(
      {required this.label,
      required this.value,
      required this.color,
      this.textColor});

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.textDark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
          color: color, borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: fg, fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label,
              style: TextStyle(
                  color: fg.withOpacity(.88), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(
        child: Column(
          children: [
            Text('📋', style: TextStyle(fontSize: 42)),
            SizedBox(height: 10),
            Text('لا توجد تقارير بعد',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            SizedBox(height: 4),
            Text('ابدأ بتوثيق أول ضرر لديك',
                style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
