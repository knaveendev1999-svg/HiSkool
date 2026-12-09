/// Represents a student record for attendance tracking in HiSkool.
class StudentModel {
  /// Unique student identifier.
  final String id;

  /// Numeric roll number assigned to the student.
  final int rollNo;

  /// Full name of the student.
  final String name;

  /// Optional guardian contact number; may be null if not yet updated.
  final String? guardianPhone;

  /// Current attendance status (defaults to `true` = Present).
  final bool isPresent;

  const StudentModel({
    required this.id,
    required this.rollNo,
    required this.name,
    this.guardianPhone,
    this.isPresent = true,
  });

  /// Creates a copy of this student with optional overrides.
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

  /// Serializes this student to a JSON-compatible map for local storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rollNo': rollNo,
      'name': name,
      'guardianPhone': guardianPhone,
      'isPresent': isPresent,
    };
  }

  /// Serializes only the required fields for the absent-student sync payload.
  Map<String, dynamic> toSyncJson() {
    return {
      'id': id,
      'name': name,
      'rollNo': rollNo,
    };
  }

  /// Deserializes a [StudentModel] from a JSON map.
  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id']?.toString() ?? '',
      rollNo: (json['rollNo'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? 'Unknown Student',
      guardianPhone: json['guardianPhone'] as String?,
      isPresent: json['isPresent'] as bool? ?? true,
    );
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
  int get hashCode =>
      Object.hash(id, rollNo, name, guardianPhone, isPresent);

  /// Default dummy dataset with at least 5 students and at least 2 null phones.
  static List<StudentModel> dummyStudents() {
    return [
      StudentModel(
        id: 'STU-001',
        rollNo: 101,
        name: 'Aarav Sharma',
        guardianPhone: '+91 98765 43210',
        isPresent: true,
      ),
      StudentModel(
        id: 'STU-002',
        rollNo: 102,
        name: 'Ananya Verma',
        guardianPhone: null,
        isPresent: true,
      ),
      StudentModel(
        id: 'STU-003',
        rollNo: 103,
        name: 'Rohan Mehta',
        guardianPhone: '+91 91234 56789',
        isPresent: false,
      ),
      StudentModel(
        id: 'STU-004',
        rollNo: 104,
        name: 'Priya Nair',
        guardianPhone: '+91 99887 76655',
        isPresent: true,
      ),
      StudentModel(
        id: 'STU-005',
        rollNo: 105,
        name: 'Kabir Khan',
        guardianPhone: null,
        isPresent: true,
      ),
      StudentModel(
        id: 'STU-006',
        rollNo: 106,
        name: 'Sneha Iyer',
        guardianPhone: '+91 97654 32109',
        isPresent: false,
      ),
      StudentModel(
        id: 'STU-007',
        rollNo: 107,
        name: 'Devansh Patel',
        guardianPhone: null,
        isPresent: true,
      ),
      StudentModel(
        id: 'STU-008',
        rollNo: 108,
        name: 'Meera Joshi',
        guardianPhone: '+91 90123 45678',
        isPresent: true,
      ),
    ];
  }
}
