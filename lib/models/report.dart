class Report {
  final int? id;
  final String title;
  final String propertyType;
  final String damageLevel;
  final String description;
  final double latitude;
  final double longitude;
  final String address;
  final List<String> imagePaths;
  final String status; // draft | sent | review | accepted
  final DateTime createdAt;
  final String reportNumber;

  Report({
    this.id,
    required this.title,
    required this.propertyType,
    required this.damageLevel,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.imagePaths,
    this.status = 'draft',
    required this.createdAt,
    required this.reportNumber,
  });

  Report copyWith({String? status}) {
    return Report(
      id: id,
      title: title,
      propertyType: propertyType,
      damageLevel: damageLevel,
      description: description,
      latitude: latitude,
      longitude: longitude,
      address: address,
      imagePaths: imagePaths,
      status: status ?? this.status,
      createdAt: createdAt,
      reportNumber: reportNumber,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'propertyType': propertyType,
        'damageLevel': damageLevel,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'imagePaths': imagePaths.join('|'),
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'reportNumber': reportNumber,
      };

  factory Report.fromMap(Map<String, dynamic> m) => Report(
        id: m['id'],
        title: m['title'],
        propertyType: m['propertyType'],
        damageLevel: m['damageLevel'],
        description: m['description'] ?? '',
        latitude: (m['latitude'] as num).toDouble(),
        longitude: (m['longitude'] as num).toDouble(),
        address: m['address'] ?? '',
        imagePaths:
            m['imagePaths'] != null && (m['imagePaths'] as String).isNotEmpty
                ? (m['imagePaths'] as String).split('|')
                : [],
        status: m['status'] ?? 'draft',
        createdAt: DateTime.parse(m['createdAt']),
        reportNumber: m['reportNumber'],
      );

  String get statusLabel {
    switch (status) {
      case 'sent':
        return 'مُرسَل';
      case 'review':
        return 'قيد المراجعة';
      case 'accepted':
        return 'مقبول';
      default:
        return 'مسودة';
    }
  }
}
