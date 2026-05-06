import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/report_provider.dart';
import 'step2_screen.dart';

class Step1Screen extends StatefulWidget {
  const Step1Screen({super.key});

  @override
  State<Step1Screen> createState() => _Step1ScreenState();
}

class _Step1ScreenState extends State<Step1Screen> {
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context);
    final canContinue =
        provider.propertyType.isNotEmpty && provider.damageLevel.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة بلاغ')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _StepHeader(
                title: 'بيانات الضرر', subtitle: 'الخطوة 1 من 3', step: 1),
            const SizedBox(height: 20),
            const Text('نوع العقار',
                style: TextStyle(
                    color: AppColors.textMuted, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: AppStrings.propertyTypes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.25,
              ),
              itemBuilder: (context, index) {
                final label = AppStrings.propertyTypes[index];
                final icon = AppStrings.propertyIcons[index];
                return _SelectCard(
                  label: label,
                  icon: icon,
                  selected: provider.propertyType == label,
                  onTap: () => provider.updatePropertyType(label),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text('درجة الضرر',
                style: TextStyle(
                    color: AppColors.textMuted, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Row(
              children: AppStrings.damageLevels.map((level) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _DamageChip(
                      label: level,
                      selected: provider.damageLevel == level,
                      onTap: () => provider.updateDamageLevel(level),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('وصف مختصر',
                style: TextStyle(
                    color: AppColors.textMuted, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 4,
              onChanged: provider.updateDescription,
              decoration: const InputDecoration(
                hintText:
                    'مثال: تضرر المنزل بشكل كبير في الطابق الأول والثاني...',
              ),
            ),
            const SizedBox(height: 26),
            ElevatedButton(
              onPressed: canContinue
                  ? () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const Step2Screen()))
                  : null,
              child: const Text('التالي ← الصور والموقع'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final int step;

  const _StepHeader(
      {required this.title, required this.subtitle, required this.step});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(3, (index) {
              final active = index < step;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsetsDirectional.only(end: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _SelectCard extends StatelessWidget {
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _SelectCard(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.card,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.textDark,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DamageChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DamageChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 48,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.primary : AppColors.textMuted,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}
