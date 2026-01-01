import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('students.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        mobileNumber TEXT NOT NULL,
        rollNumber TEXT NOT NULL UNIQUE,
        registerNumber TEXT NOT NULL UNIQUE,
        dateOfBirth TEXT NOT NULL,
        gender TEXT NOT NULL,
        bloodGroup TEXT NOT NULL,
        aadharNumber TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Create indexes for faster searching
    await db.execute('CREATE INDEX idx_roll_number ON students (rollNumber)');
    await db.execute(
      'CREATE INDEX idx_register_number ON students (registerNumber)',
    );
    await db.execute('CREATE INDEX idx_name ON students (name)');
  }

  // Insert a new student
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(
      'students',
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // Get all students
  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      orderBy: 'rollNumber ASC',
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Get student by ID
  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  // Update student
  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  // Delete student
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // Delete all students
  Future<int> deleteAllStudents() async {
    final db = await database;
    return await db.delete('students');
  }

  // Search students
  Future<List<Student>> searchStudents(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: '''
        name LIKE ? OR 
        rollNumber LIKE ? OR 
        registerNumber LIKE ? OR 
        mobileNumber LIKE ?
      ''',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'rollNumber ASC',
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Filter students by gender
  Future<List<Student>> filterByGender(String gender) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'gender = ?',
      whereArgs: [gender],
      orderBy: 'rollNumber ASC',
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Filter students by blood group
  Future<List<Student>> filterByBloodGroup(String bloodGroup) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: 'bloodGroup = ?',
      whereArgs: [bloodGroup],
      orderBy: 'rollNumber ASC',
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Filter students by both gender and blood group
  Future<List<Student>> filterStudents({
    String? gender,
    String? bloodGroup,
    String? searchQuery,
  }) async {
    final db = await database;

    List<String> conditions = [];
    List<dynamic> args = [];

    if (gender != null && gender.isNotEmpty) {
      conditions.add('gender = ?');
      args.add(gender);
    }

    if (bloodGroup != null && bloodGroup.isNotEmpty) {
      conditions.add('bloodGroup = ?');
      args.add(bloodGroup);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      conditions.add('''
        (name LIKE ? OR 
        rollNumber LIKE ? OR 
        registerNumber LIKE ? OR 
        mobileNumber LIKE ?)
      ''');
      args.addAll([
        '%$searchQuery%',
        '%$searchQuery%',
        '%$searchQuery%',
        '%$searchQuery%',
      ]);
    }

    String? whereClause = conditions.isNotEmpty
        ? conditions.join(' AND ')
        : null;

    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      where: whereClause,
      whereArgs: args.isNotEmpty ? args : null,
      orderBy: 'rollNumber ASC',
    );
    return List.generate(maps.length, (i) => Student.fromMap(maps[i]));
  }

  // Get student count
  Future<int> getStudentCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM students');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Get gender count
  Future<Map<String, int>> getGenderCount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT gender, COUNT(*) as count 
      FROM students 
      GROUP BY gender
    ''');

    Map<String, int> genderCount = {};
    for (var row in result) {
      genderCount[row['gender'] as String] = row['count'] as int;
    }
    return genderCount;
  }

  // Get blood group count
  Future<Map<String, int>> getBloodGroupCount() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT bloodGroup, COUNT(*) as count 
      FROM students 
      GROUP BY bloodGroup
    ''');

    Map<String, int> bloodGroupCount = {};
    for (var row in result) {
      bloodGroupCount[row['bloodGroup'] as String] = row['count'] as int;
    }
    return bloodGroupCount;
  }

  // Check if roll number exists
  Future<bool> rollNumberExists(String rollNumber, {int? excludeId}) async {
    final db = await database;
    String query =
        'SELECT COUNT(*) as count FROM students WHERE rollNumber = ?';
    List<dynamic> args = [rollNumber];

    if (excludeId != null) {
      query += ' AND id != ?';
      args.add(excludeId);
    }

    final result = await db.rawQuery(query, args);
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  // Check if register number exists
  Future<bool> registerNumberExists(
    String registerNumber, {
    int? excludeId,
  }) async {
    final db = await database;
    String query =
        'SELECT COUNT(*) as count FROM students WHERE registerNumber = ?';
    List<dynamic> args = [registerNumber];

    if (excludeId != null) {
      query += ' AND id != ?';
      args.add(excludeId);
    }

    final result = await db.rawQuery(query, args);
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }

  // Bulk insert students (for import)
  Future<Map<String, dynamic>> bulkInsertStudents(
    List<Student> students,
  ) async {
    int successCount = 0;
    int duplicateCount = 0;
    List<String> duplicates = [];

    for (var student in students) {
      bool rollExists = await rollNumberExists(student.rollNumber);
      bool regExists = await registerNumberExists(student.registerNumber);

      if (rollExists || regExists) {
        duplicateCount++;
        if (rollExists) {
          duplicates.add('Roll: ${student.rollNumber}');
        }
        if (regExists) {
          duplicates.add('Reg: ${student.registerNumber}');
        }
      } else {
        try {
          await insertStudent(student);
          successCount++;
        } catch (e) {
          duplicateCount++;
        }
      }
    }

    return {
      'success': successCount,
      'duplicates': duplicateCount,
      'duplicateList': duplicates,
    };
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
