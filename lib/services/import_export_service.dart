import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/student_model.dart';
import '../database/database_helper.dart';

class ImportExportService {
  static final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Request storage permission
  static Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (status.isDenied) {
        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus.isGranted;
      }
      return status.isGranted;
    }
    return true;
  }

  // Export to CSV
  static Future<String?> exportToCSV(
    List<Student> students, {
    String? fileName,
  }) async {
    try {
      List<List<dynamic>> rows = [];

      // Add headers
      rows.add(Student.csvHeaders());

      // Add student data
      for (var student in students) {
        rows.add(student.toCsvRow());
      }

      String csv = const ListToCsvConverter().convert(rows);

      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/${fileName ?? 'students_${DateTime.now().millisecondsSinceEpoch}'}.csv',
      );
      await file.writeAsString(csv);

      return file.path;
    } catch (e) {
      debugPrint('Error exporting CSV: $e');
      return null;
    }
  }

  // Export to Excel
  static Future<String?> exportToExcel(
    List<Student> students, {
    String? fileName,
  }) async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Students'];

      // Add headers
      List<String> headers = Student.csvHeaders();
      for (int i = 0; i < headers.length; i++) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
          ..value = TextCellValue(headers[i])
          ..cellStyle = CellStyle(
            bold: true,
            horizontalAlign: HorizontalAlign.Center,
          );
      }

      // Add student data
      for (int rowIndex = 0; rowIndex < students.length; rowIndex++) {
        List<dynamic> row = students[rowIndex].toCsvRow();
        for (int colIndex = 0; colIndex < row.length; colIndex++) {
          sheet
              .cell(
                CellIndex.indexByColumnRow(
                  columnIndex: colIndex,
                  rowIndex: rowIndex + 1,
                ),
              )
              .value = TextCellValue(
            row[colIndex].toString(),
          );
        }
      }

      // Auto-fit columns
      for (int i = 0; i < headers.length; i++) {
        sheet.setColumnWidth(i, 20);
      }

      // Remove default sheet
      excel.delete('Sheet1');

      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/${fileName ?? 'students_${DateTime.now().millisecondsSinceEpoch}'}.xlsx',
      );

      List<int>? bytes = excel.encode();
      if (bytes != null) {
        await file.writeAsBytes(bytes);
        return file.path;
      }
      return null;
    } catch (e) {
      debugPrint('Error exporting Excel: $e');
      return null;
    }
  }

  // Share exported file
  static Future<void> shareFile(String filePath) async {
    try {
      await Share.shareXFiles([XFile(filePath)]);
    } catch (e) {
      debugPrint('Error sharing file: $e');
    }
  }

  // Import from CSV
  static Future<Map<String, dynamic>> importFromCSV() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result == null || result.files.single.path == null) {
        return {'success': false, 'message': 'No file selected'};
      }

      final file = File(result.files.single.path!);
      final csvString = await file.readAsString();

      List<List<dynamic>> rows = const CsvToListConverter().convert(csvString);

      if (rows.isEmpty) {
        return {'success': false, 'message': 'Empty file'};
      }

      // Skip header row
      List<Student> students = [];
      for (int i = 1; i < rows.length; i++) {
        if (rows[i].length >= 10) {
          students.add(
            Student(
              name: rows[i][0].toString(),
              mobileNumber: rows[i][1].toString(),
              rollNumber: rows[i][2].toString(),
              registerNumber: rows[i][3].toString(),
              dateOfBirth: rows[i][4].toString(),
              gender: rows[i][5].toString(),
              bloodGroup: rows[i][6].toString(),
              aadharNumber: rows[i][7].toString(),
              email: rows[i][8].toString(),
              address: rows[i][9].toString(),
            ),
          );
        }
      }

      final importResult = await _dbHelper.bulkInsertStudents(students);

      return {
        'success': true,
        'imported': importResult['success'],
        'duplicates': importResult['duplicates'],
        'duplicateList': importResult['duplicateList'],
      };
    } catch (e) {
      debugPrint('Error importing CSV: $e');
      return {'success': false, 'message': 'Error importing file: $e'};
    }
  }

  // Import from Excel
  static Future<Map<String, dynamic>> importFromExcel() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result == null || result.files.single.path == null) {
        return {'success': false, 'message': 'No file selected'};
      }

      final bytes = File(result.files.single.path!).readAsBytesSync();
      var excel = Excel.decodeBytes(bytes);

      List<Student> students = [];

      for (var table in excel.tables.keys) {
        var sheet = excel.tables[table];
        if (sheet == null) continue;

        for (int rowIndex = 1; rowIndex < sheet.maxRows; rowIndex++) {
          var row = sheet.row(rowIndex);
          if (row.length >= 10) {
            students.add(
              Student(
                name: _getCellValue(row[0]),
                mobileNumber: _getCellValue(row[1]),
                rollNumber: _getCellValue(row[2]),
                registerNumber: _getCellValue(row[3]),
                dateOfBirth: _getCellValue(row[4]),
                gender: _getCellValue(row[5]),
                bloodGroup: _getCellValue(row[6]),
                aadharNumber: _getCellValue(row[7]),
                email: _getCellValue(row[8]),
                address: _getCellValue(row[9]),
              ),
            );
          }
        }
        break; // Only process first sheet
      }

      final importResult = await _dbHelper.bulkInsertStudents(students);

      return {
        'success': true,
        'imported': importResult['success'],
        'duplicates': importResult['duplicates'],
        'duplicateList': importResult['duplicateList'],
      };
    } catch (e) {
      debugPrint('Error importing Excel: $e');
      return {'success': false, 'message': 'Error importing file: $e'};
    }
  }

  static String _getCellValue(Data? cell) {
    if (cell == null || cell.value == null) return '';
    return cell.value.toString();
  }

  // Export and share CSV
  static Future<void> exportAndShareCSV(List<Student> students) async {
    final path = await exportToCSV(students);
    if (path != null) {
      await shareFile(path);
    }
  }

  // Export and share Excel
  static Future<void> exportAndShareExcel(List<Student> students) async {
    final path = await exportToExcel(students);
    if (path != null) {
      await shareFile(path);
    }
  }
}
