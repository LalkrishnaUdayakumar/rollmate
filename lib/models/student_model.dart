class Student {
  final int? id;
  final String name;
  final String mobileNumber;
  final String rollNumber;
  final String registerNumber;
  final String dateOfBirth;
  final String gender;
  final String bloodGroup;
  final String aadharNumber;
  final String email;
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  Student({
    this.id,
    required this.name,
    required this.mobileNumber,
    required this.rollNumber,
    required this.registerNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodGroup,
    required this.aadharNumber,
    required this.email,
    required this.address,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert Student to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobileNumber': mobileNumber,
      'rollNumber': rollNumber,
      'registerNumber': registerNumber,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'bloodGroup': bloodGroup,
      'aadharNumber': aadharNumber,
      'email': email,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Student from Map (database row)
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      mobileNumber: map['mobileNumber'] as String? ?? '',
      rollNumber: map['rollNumber'] as String? ?? '',
      registerNumber: map['registerNumber'] as String? ?? '',
      dateOfBirth: map['dateOfBirth'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      bloodGroup: map['bloodGroup'] as String? ?? '',
      aadharNumber: map['aadharNumber'] as String? ?? '',
      email: map['email'] as String? ?? '',
      address: map['address'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  // Create a copy with optional new values
  Student copyWith({
    int? id,
    String? name,
    String? mobileNumber,
    String? rollNumber,
    String? registerNumber,
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? aadharNumber,
    String? email,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      rollNumber: rollNumber ?? this.rollNumber,
      registerNumber: registerNumber ?? this.registerNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      aadharNumber: aadharNumber ?? this.aadharNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Format student details for copying
  String toFormattedString() {
    return '''Name        : $name
Roll No     : $rollNumber
Register No : $registerNumber
Mobile      : $mobileNumber
DOB         : $dateOfBirth
Gender      : $gender
Blood Group : $bloodGroup
Aadhar No   : $aadharNumber
Email       : $email
Address     : $address''';
  }

  // Short format for list copying
  String toShortString(int index) {
    return '$index. $name | Roll: $rollNumber | Reg: $registerNumber | $mobileNumber';
  }

  // Convert to CSV row
  List<dynamic> toCsvRow() {
    return [
      name,
      mobileNumber,
      rollNumber,
      registerNumber,
      dateOfBirth,
      gender,
      bloodGroup,
      aadharNumber,
      email,
      address,
    ];
  }

  // CSV headers
  static List<String> csvHeaders() {
    return [
      'Name',
      'Mobile Number',
      'Roll Number',
      'Register Number',
      'Date of Birth',
      'Gender',
      'Blood Group',
      'Aadhar Number',
      'Email',
      'Address',
    ];
  }

  @override
  String toString() {
    return 'Student{id: $id, name: $name, rollNumber: $rollNumber, registerNumber: $registerNumber}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student &&
        other.id == id &&
        other.rollNumber == rollNumber &&
        other.registerNumber == registerNumber;
  }

  @override
  int get hashCode =>
      id.hashCode ^ rollNumber.hashCode ^ registerNumber.hashCode;
}

// Gender options
class GenderOptions {
  static const List<String> values = ['Male', 'Female', 'Other'];
}

// Blood group options
class BloodGroupOptions {
  static const List<String> values = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
}
