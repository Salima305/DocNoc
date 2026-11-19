class SpecialtyModel {
  final String id;
  final String name;
  final bool isActive;

  const SpecialtyModel({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory SpecialtyModel.fromJson(Map<String, dynamic> json) {
    return SpecialtyModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isActive: json['isActive'] == true,
    );
  }
}
