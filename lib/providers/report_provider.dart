import 'package:flutter/material.dart';

import '../core/database/db_helper.dart';
import '../models/report.dart';

class ReportProvider extends ChangeNotifier {
  List<Report> _reports = [];

  List<Report> get reports => _reports;

  String propertyType = '';
  String damageLevel = '';
  String description = '';
  List<String> imagePaths = [];

  double? latitude;
  double? longitude;
  String address = '';

  Future<void> loadReports() async {
    _reports = await DBHelper.getAllReports();
    notifyListeners();
  }

  void updatePropertyType(String value) {
    propertyType = value;
    notifyListeners();
  }

  void updateDamageLevel(String value) {
    damageLevel = value;
    notifyListeners();
  }

  void updateDescription(String value) {
    description = value;
    notifyListeners();
  }

  void addImage(String path) {
    imagePaths.add(path);
    notifyListeners();
  }

  void removeImage(String path) {
    imagePaths.remove(path);
    notifyListeners();
  }

  void updateLocation({
    required double lat,
    required double lng,
    String? locationAddress,
  }) {
    latitude = lat;
    longitude = lng;
    address = locationAddress ?? '';
    notifyListeners();
  }

  Future<Report> saveReport(String title) async {
    final report = Report(
      title: title.trim().isEmpty ? 'بلاغ ضرر' : title.trim(),
      propertyType: propertyType,
      damageLevel: damageLevel,
      description: description,
      latitude: latitude ?? 0.0,
      longitude: longitude ?? 0.0,
      address: address,
      imagePaths: List<String>.from(imagePaths),
      createdAt: DateTime.now(),
      reportNumber: _generateNumber(),
    );

    final insertedId = await DBHelper.insertReport(report);

    final savedReport = Report(
      id: insertedId,
      title: report.title,
      propertyType: report.propertyType,
      damageLevel: report.damageLevel,
      description: report.description,
      latitude: report.latitude,
      longitude: report.longitude,
      address: report.address,
      imagePaths: report.imagePaths,
      status: report.status,
      createdAt: report.createdAt,
      reportNumber: report.reportNumber,
    );

    await loadReports();

    return savedReport;
  }

  Future<void> deleteReport(int id) async {
    await DBHelper.deleteReport(id);
    await loadReports();
  }

  Future<void> updateReportStatus(int id, String status) async {
    await DBHelper.updateStatus(id, status);
    await loadReports();
  }

  Future<void> deleteAllReports() async {
    await DBHelper.deleteAll();
    await loadReports();
  }

  String _generateNumber() {
    final year = DateTime.now().year;
    final number = (_reports.length + 1).toString().padLeft(5, '0');
    return 'WTQ-$year-$number';
  }

  void resetForm() {
    propertyType = '';
    damageLevel = '';
    description = '';
    imagePaths = [];
    latitude = null;
    longitude = null;
    address = '';
    notifyListeners();
  }
}
