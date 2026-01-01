// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../models/student_model.dart';
import '../providers/theme_provider.dart';
import '../services/import_export_service.dart';
import 'student_list_screen.dart';
import 'add_edit_student_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  int _totalStudents = 0;
  Map<String, int> _genderCount = {};
  Map<String, int> _bloodGroupCount = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    final total = await _dbHelper.getStudentCount();
    final gender = await _dbHelper.getGenderCount();
    final blood = await _dbHelper.getBloodGroupCount();

    setState(() {
      _totalStudents = total;
      _genderCount = gender;
      _bloodGroupCount = blood;
      _isLoading = false;
    });
  }

  void _showImportDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Import Students',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.table_chart, color: Colors.green),
              ),
              title: const Text('Import from Excel'),
              subtitle: const Text('.xlsx, .xls files'),
              onTap: () async {
                Navigator.pop(context);
                await _importFromExcel();
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.description, color: Colors.blue),
              ),
              title: const Text('Import from CSV'),
              subtitle: const Text('.csv files'),
              onTap: () async {
                Navigator.pop(context);
                await _importFromCSV();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showExportDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Export Students',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.table_chart, color: Colors.green),
              ),
              title: const Text('Export to Excel'),
              subtitle: const Text('.xlsx format'),
              onTap: () async {
                Navigator.pop(context);
                await _exportToExcel();
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.description, color: Colors.blue),
              ),
              title: const Text('Export to CSV'),
              subtitle: const Text('.csv format'),
              onTap: () async {
                Navigator.pop(context);
                await _exportToCSV();
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _importFromExcel() async {
    _showLoadingDialog('Importing...');
    final result = await ImportExportService.importFromExcel();
    Navigator.pop(context);

    if (result['success']) {
      _showImportResultDialog(result);
      _loadDashboardData();
    } else {
      _showErrorSnackBar(result['message'] ?? 'Import failed');
    }
  }

  Future<void> _importFromCSV() async {
    _showLoadingDialog('Importing...');
    final result = await ImportExportService.importFromCSV();
    Navigator.pop(context);

    if (result['success']) {
      _showImportResultDialog(result);
      _loadDashboardData();
    } else {
      _showErrorSnackBar(result['message'] ?? 'Import failed');
    }
  }

  Future<void> _exportToExcel() async {
    _showLoadingDialog('Exporting...');
    final students = await _dbHelper.getAllStudents();
    await ImportExportService.exportAndShareExcel(students);
    Navigator.pop(context);
    _showSuccessSnackBar('Excel file ready to share!');
  }

  Future<void> _exportToCSV() async {
    _showLoadingDialog('Exporting...');
    final students = await _dbHelper.getAllStudents();
    await ImportExportService.exportAndShareCSV(students);
    Navigator.pop(context);
    _showSuccessSnackBar('CSV file ready to share!');
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(message),
          ],
        ),
      ),
    );
  }

  void _showImportResultDialog(Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text('Import Complete'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Successfully imported: ${result['imported']} students'),
            if (result['duplicates'] > 0)
              Text(
                'Duplicates skipped: ${result['duplicates']}',
                style: const TextStyle(color: Colors.orange),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Adi's RollMate"),
        actions: [
          IconButton(
            icon: Icon(
              Provider.of<ThemeProvider>(context).isDarkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Total Students Card
                    _buildTotalStudentsCard(colorScheme),
                    const SizedBox(height: 20),

                    // Quick Actions
                    _buildQuickActions(colorScheme),
                    const SizedBox(height: 20),

                    // Gender Summary
                    _buildSectionTitle('Gender Summary'),
                    const SizedBox(height: 10),
                    _buildGenderSummary(colorScheme),
                    const SizedBox(height: 20),

                    // Blood Group Summary
                    _buildSectionTitle('Blood Group Summary'),
                    const SizedBox(height: 10),
                    _buildBloodGroupSummary(colorScheme),
                    const SizedBox(height: 20),

                    // Import/Export Section
                    _buildSectionTitle('Data Management'),
                    const SizedBox(height: 10),
                    _buildDataManagement(colorScheme),
                  ],
                ),
              ),
            ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () async {
      //     await Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => const AddEditStudentScreen(),
      //       ),
      //     );
      //     _loadDashboardData();
      //   },
      //   icon: const Icon(Icons.add),
      //   label: const Text('Add Student'),
      // ),
    );
  }

  Widget _buildTotalStudentsCard(ColorScheme colorScheme) {
    return Card(
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const StudentListScreen()),
          );
          _loadDashboardData();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.people, size: 48, color: colorScheme.primary),
              const SizedBox(height: 10),
              Text(
                '$_totalStudents',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              Text(
                'Total Students',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Tap to view all students',
                style: TextStyle(fontSize: 12, color: colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            icon: Icons.person_add,
            label: 'Add Student',
            color: Colors.green,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddEditStudentScreen(),
                ),
              );
              _loadDashboardData();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            icon: Icons.list_alt,
            label: 'View All',
            color: Colors.blue,
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StudentListScreen(),
                ),
              );
              _loadDashboardData();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildGenderSummary(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildGenderItem(
              icon: Icons.male,
              label: 'Male',
              count: _genderCount['Male'] ?? 0,
              color: Colors.blue,
            ),
            Container(
              height: 50,
              width: 1,
              color: colorScheme.outline.withOpacity(0.3),
            ),
            _buildGenderItem(
              icon: Icons.female,
              label: 'Female',
              count: _genderCount['Female'] ?? 0,
              color: Colors.pink,
            ),
            Container(
              height: 50,
              width: 1,
              color: colorScheme.outline.withOpacity(0.3),
            ),
            _buildGenderItem(
              icon: Icons.transgender,
              label: 'Other',
              count: _genderCount['Other'] ?? 0,
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderItem({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildBloodGroupSummary(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: BloodGroupOptions.values.map((bloodGroup) {
            final count = _bloodGroupCount[bloodGroup] ?? 0;
            return Container(
              width: (MediaQuery.of(context).size.width - 80) / 4,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: count > 0
                    ? Colors.red.withOpacity(0.1)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: count > 0
                      ? Colors.red.withOpacity(0.3)
                      : colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    bloodGroup,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: count > 0
                          ? Colors.red
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: count > 0
                          ? Colors.red
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDataManagement(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _showImportDialog,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Import'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _totalStudents > 0 ? _showExportDialog : null,
                    icon: const Icon(Icons.download),
                    label: const Text('Export'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Import students from Excel/CSV or export your data',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
