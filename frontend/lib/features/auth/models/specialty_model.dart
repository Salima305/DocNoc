class Specialty {
  final String id;
  final String name;

  const Specialty({required this.id, required this.name});

  factory Specialty.fromJson(Map<String, dynamic> json) {
    return Specialty(id: json['_id'].toString(), name: json['name'] as String);
  }
}
