class UserModel {
  final String fullName;
  final String phone;
  final String nationalId;
  final String area;

  const UserModel({
    required this.fullName,
    required this.phone,
    required this.nationalId,
    required this.area,
  });

  Map<String, String> toMap() => {
        'fullName': fullName,
        'phone': phone,
        'nationalId': nationalId,
        'area': area,
      };

  factory UserModel.fromMap(Map<String, String> m) => UserModel(
        fullName: m['fullName'] ?? '',
        phone: m['phone'] ?? '',
        nationalId: m['nationalId'] ?? '',
        area: m['area'] ?? '',
      );
}
