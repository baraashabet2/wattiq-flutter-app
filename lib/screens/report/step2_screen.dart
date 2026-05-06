import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/services/location_service.dart';
import '../../providers/report_provider.dart';
import 'step3_screen.dart';

class Step2Screen extends StatefulWidget {
  const Step2Screen({super.key});

  @override
  State<Step2Screen> createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _addressController = TextEditingController();
  bool _loadingLocation = false;

  Future<void> _pickImage(ImageSource source) async {
    final provider = Provider.of<ReportProvider>(context, listen: false);

    final image = await _picker.pickImage(source: source, imageQuality: 82);
    if (image != null) provider.addImage(image.path);
  }

  Future<void> _getLocation() async {
    final provider = Provider.of<ReportProvider>(context, listen: false);
    setState(() => _loadingLocation = true);

    try {
      final position = await LocationService.getCurrentLocation();
      if (!mounted) return;

      if (position != null) {
        provider.updateLocation(
          lat: position.latitude,
          lng: position.longitude,
          locationAddress: _addressController.text.trim().isEmpty
              ? 'تم تحديد الموقع تلقائياً'
              : _addressController.text.trim(),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('تعذر تحديد الموقع، تأكد من تفعيل GPS والصلاحيات')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReportProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('الصور والموقع')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _StepHeader(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              ),
              child: Column(
                children: [
                  Container(
                    height: 118,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSoft,
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: const Center(
                        child: Text('📷', style: TextStyle(fontSize: 42))),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera_rounded),
                          label: const Text('التقاط'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_rounded),
                          label: const Text('المعرض'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.imagePaths.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == provider.imagePaths.length) {
                    return InkWell(
                      onTap: () => _pickImage(ImageSource.camera),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      child: Container(
                        width: 92,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                          border: Border.all(
                              color: AppColors.borderLight,
                              style: BorderStyle.solid),
                        ),
                        child: const Icon(Icons.add_rounded,
                            color: AppColors.textMuted),
                      ),
                    );
                  }

                  final path = provider.imagePaths[index];
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        child: Image.file(File(path),
                            width: 92, height: 92, fit: BoxFit.cover),
                      ),
                      PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: GestureDetector(
                          onTap: () => provider.removeImage(path),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                                color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Icons.close_rounded,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _LocationCard(
              loading: _loadingLocation,
              latitude: provider.latitude,
              longitude: provider.longitude,
              onRefresh: _getLocation,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              onChanged: (value) {
                if (provider.latitude != null && provider.longitude != null) {
                  provider.updateLocation(
                      lat: provider.latitude!,
                      lng: provider.longitude!,
                      locationAddress: value);
                }
              },
              decoration: const InputDecoration(
                labelText: 'العنوان',
                hintText: 'مثال: حي الشجاعية، غزة',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const Step3Screen())),
              child: const Text('التالي ← مراجعة وإرسال'),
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
          const Text('الصور والموقع',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          const Text('الخطوة 2 من 3',
              style: TextStyle(
                  color: AppColors.textMuted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            children: List.generate(3, (index) {
              final active = index < 2;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsetsDirectional.only(end: index == 2 ? 0 : 6),
                  decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.surfaceAlt,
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

class _LocationCard extends StatelessWidget {
  final bool loading;
  final double? latitude;
  final double? longitude;
  final VoidCallback onRefresh;

  const _LocationCard(
      {required this.loading,
      required this.latitude,
      required this.longitude,
      required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final hasLocation = latitude != null && longitude != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color:
                    hasLocation ? AppColors.greenLight : AppColors.amberLight,
                borderRadius: BorderRadius.circular(14)),
            child: Icon(
                hasLocation
                    ? Icons.location_on_rounded
                    : Icons.location_searching_rounded,
                color: hasLocation ? AppColors.green : AppColors.amber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hasLocation ? 'الموقع الجغرافي' : 'لم يتم تحديد الموقع',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(
                  hasLocation
                      ? '${latitude!.toStringAsFixed(4)}°N, ${longitude!.toStringAsFixed(4)}°E'
                      : 'اضغط إعادة المحاولة بعد تفعيل GPS',
                  style:
                      const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : IconButton(
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
    );
  }
}
