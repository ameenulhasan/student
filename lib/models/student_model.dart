/// Represents a student record with attendance and optional guardian contact.
class StudentModel {
  const StudentModel({
    required this.id,
    required this.rollNo,
    required this.name,
    this.guardianPhone,
    this.isPresent = true,
  });

  /// Creates a [StudentModel] from a JSON map.
  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String,
      rollNo: (json['rollNo'] as num).toInt(),
      name: json['name'] as String,
      guardianPhone: json['guardianPhone'] as String?,
      isPresent: json['isPresent'] as bool? ?? true,
    );
  }

  final String id;
  final int rollNo;
  final String name;
  final String? guardianPhone;
  final bool isPresent;

  /// Returns a copy of this [StudentModel] with the given fields replaced.
  StudentModel copyWith({
    String? id,
    int? rollNo,
    String? name,
    String? guardianPhone,
    bool clearGuardianPhone = false,
    bool? isPresent,
  }) {
    return StudentModel(
      id: id ?? this.id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      guardianPhone:
          clearGuardianPhone ? null : (guardianPhone ?? this.guardianPhone),
      isPresent: isPresent ?? this.isPresent,
    );
  }

  /// Converts this [StudentModel] into a JSON-serializable map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'rollNo': rollNo,
      'name': name,
      'guardianPhone': guardianPhone,
      'isPresent': isPresent,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StudentModel &&
        other.id == id &&
        other.rollNo == rollNo &&
        other.name == name &&
        other.guardianPhone == guardianPhone &&
        other.isPresent == isPresent;
  }

  @override
  int get hashCode => Object.hash(id, rollNo, name, guardianPhone, isPresent);

  @override
  String toString() {
    return 'StudentModel('
        'id: $id, '
        'rollNo: $rollNo, '
        'name: $name, '
        'guardianPhone: $guardianPhone, '
        'isPresent: $isPresent'
        ')';
  }
}
