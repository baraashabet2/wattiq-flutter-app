import 'dart:io';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/services/pdf_service.dart';
import '../../models/report.dart';
import '../../providers/report_provider.dart';
import '../home_screen.dart';

class Step3Screen extends StatefulWidget {
  const Step3Screen({super.key});

  @override
  State<Step3Screen> createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  final TextEditingController titleController =
      TextEditingController(text: 'منزل العائلة');
  bool _isSaving = false;
  Report? _lastReport;

  Future<Report> _saveReportIfNeeded() async {
    if (_lastReport != null) return _lastReport!;
    final provider = Provider.of<ReportProvider>(context, listen: false);
    final report = await provider.saveReport(titleController.text);
    _lastReport = report;
    return report;
  }

  Future<void> _generatePdf({bool markAsSent = false}) async {
    final provider = Provider.of<ReportProvider>(context, listen: false);

    setState(() => _isSaving = true);

    try {
      final report = await _saveReportIfNeeded();
      final pdfFile = await PdfService.generateReport(report);
      final pdfBytes = await pdfFile.readAsBytes();

      await Printing.layoutPdf(
        name: '${report.reportNumber}.pdf',
        onLayout: (_) async => pdfBytes,
      );

      if (markAsSent && report.id != null) {
        await provider.updateReportStatus(report.id!, 'review');
      }

      provider.resetForm();

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) =>
                ConfirmationScreen(report: report, sent: markAsSent)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء توليد التقرير: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context);
    final numberPreview =
        'WTQ-${DateTime.now().year}-${(provider.reports.length + 1).toString().padLeft(5, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('التقرير النهائي')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _StepHeader(),
            const SizedBox(height: 16),
            _ReviewCard(provider: provider, titleController: titleController),
            const SizedBox(height: 14),
            const Text('إرسال إلى',
                style: TextStyle(
                    color: AppColors.textMuted, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppStrings.organizations
                  .take(3)
                  .map((org) => _OrgChip(label: org))
                  .toList(),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.greenLight,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
              child: Text(
                'رقم البلاغ: $numberPreview\nPDF جاهز للمعاينة والتحميل',
                style: const TextStyle(
                    color: Color(0xFF087057), fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed:
                  _isSaving ? null : () => _generatePdf(markAsSent: true),
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_rounded),
              label: const Text('إرسال التقرير'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _isSaving ? null : () => _generatePdf(),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('تحميل PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مراجعة التقرير',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          const Text('الخطوة 3 من 3',
              style: TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(3, (index) {
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsetsDirectional.only(end: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999)),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReportProvider provider;
  final TextEditingController titleController;

  const _ReviewCard({required this.provider, required this.titleController});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'عنوان التقرير'),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(999)),
                child: Text(
                    provider.damageLevel.isEmpty
                        ? 'غير محدد'
                        : provider.damageLevel,
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _PreviewTile(
                  color: AppColors.mint,
                  icon: provider.imagePaths.isEmpty ? '🏚️' : null,
                  imagePath: provider.imagePaths.isEmpty
                      ? null
                      : provider.imagePaths.first),
              const SizedBox(width: 10),
              const _PreviewTile(color: AppColors.cream, icon: '🧱'),
            ],
          ),
          const SizedBox(height: 14),
          _InfoRow(
              label: 'النوع',
              value: provider.propertyType.isEmpty
                  ? 'غير محدد'
                  : provider.propertyType),
          _InfoRow(
              label: 'الدرجة',
              value: provider.damageLevel.isEmpty
                  ? 'غير محدد'
                  : provider.damageLevel),
          _InfoRow(
              label: 'الموقع',
              value: provider.address.isEmpty
                  ? 'حي الشجاعية، غزة'
                  : provider.address),
          _InfoRow(
              label: 'الإحداثيات',
              value: provider.latitude == null
                  ? 'غير محدد'
                  : '${provider.latitude!.toStringAsFixed(4)}°N, ${provider.longitude!.toStringAsFixed(4)}°E'),
          _InfoRow(label: 'الصور', value: '${provider.imagePaths.length} صورة'),
          if (provider.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
              child: Text(provider.description,
                  style:
                      const TextStyle(color: AppColors.textMuted, height: 1.6)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final Color color;
  final String? icon;
  final String? imagePath;

  const _PreviewTile({required this.color, this.icon, this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Container(
          height: 96,
          color: color,
          child: imagePath == null
              ? Center(
                  child:
                      Text(icon ?? '📷', style: const TextStyle(fontSize: 30)))
              : Image.file(File(imagePath!), fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
              width: 86,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w700))),
          Expanded(
              child: Text(value,
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontWeight: FontWeight.w900))),
        ],
      ),
    );
  }
}

class _OrgChip extends StatelessWidget {
  final String label;

  const _OrgChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
          color: AppColors.blueLight, borderRadius: BorderRadius.circular(999)),
      child: Text(label,
          style: const TextStyle(
              color: Color(0xFF225C94), fontWeight: FontWeight.w900)),
    );
  }
}

class ConfirmationScreen extends StatelessWidget {
  final Report report;
  final bool sent;

  const ConfirmationScreen(
      {super.key, required this.report, this.sent = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(sent ? 'تم الإرسال' : 'تم حفظ PDF')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppSizes.radiusXl),
                border: Border.all(color: AppColors.border)),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      borderRadius: BorderRadius.circular(999)),
                  child: const Icon(Icons.check_rounded,
                      size: 48, color: AppColors.green),
                ),
                const SizedBox(height: 18),
                Text(
                  sent ? 'تم إرسال التقرير بنجاح' : 'تم توليد ملف PDF بنجاح',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text('رقم البلاغ: ${report.reportNumber}',
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w900)),
                const SizedBox(height: 18),
                const Text(
                    'يمكنك الرجوع للرئيسية ومتابعة حالة التقرير من قائمة تقاريري.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, height: 1.6)),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (_) => false,
                    );
                  },
                  child: const Text('العودة للرئيسية'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
