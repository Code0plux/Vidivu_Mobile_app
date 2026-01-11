// leave_tracker_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vidivu_app/constant/api_url.dart';

class LeaveTrackerPage extends StatefulWidget {
  @override
  _LeaveTrackerPageState createState() => _LeaveTrackerPageState();
}

class _LeaveTrackerPageState extends State<LeaveTrackerPage> {
  static const String baseUrl = ApiUrl.baseUrl+"/api"; // Replace with your backend URL
  
  final _rollController = TextEditingController();
  final _subjectController = TextEditingController();
  final _creditsController = TextEditingController();
  final _hoursController = TextEditingController(text: '1');
  
  Map<String, dynamic> userData = {};
  List<dynamic> subjects = [];
  List<dynamic> history = [];
  String? selectedSubjectId;
  bool isAddingNew = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRollNumber();
  }

  Future<void> _loadRollNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final roll = prefs.getString('roll_number');
    if (roll != null) {
      _rollController.text = roll;
      await _loadUserData();
    }
  }

  Future<void> _saveRollNumber() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('roll_number', _rollController.text);
    await _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (_rollController.text.isEmpty) return;
    
    setState(() => isLoading = true);
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/attendance/user/${_rollController.text}'),
      );
      
      if (response.statusCode == 200) {
        userData = jsonDecode(response.body);
        subjects = userData['subjects']?.values.toList() ?? [];
        history = (userData['attendanceHistory'] ?? []).reversed.toList();
        setState(() {});
      }
    } catch (e) {
      _showError('Failed to load data: $e');
    }
    setState(() => isLoading = false);
  }

  Future<void> _addSubject() async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/subject'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rollNumber': _rollController.text,
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': _subjectController.text,
          'credits': double.parse(_creditsController.text),
        }),
      );
      
      if (response.statusCode == 200) {
        await _loadUserData();
        _subjectController.clear();
        _creditsController.clear();
      } else {
        _showError('Failed to add subject');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _markAttendance() async {
    try {
      if (isAddingNew) {
        await _addSubject();
        if (subjects.isNotEmpty) {
          selectedSubjectId = subjects.firstWhere(
            (s) => s['name'] == _subjectController.text,
            orElse: () => subjects.last,
          )['id'];
        }
      }

      if (selectedSubjectId == null || selectedSubjectId == 'add_new') return;

      final response = await http.post(
        Uri.parse('$baseUrl/attendance/attendance'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rollNumber': _rollController.text,
          'subjectId': selectedSubjectId,
          'status': 'absent',
          'hours': int.parse(_hoursController.text),
        }),
      );

      if (response.statusCode == 200) {
        await _loadUserData();
        setState(() {
          selectedSubjectId = null;
          isAddingNew = false;
          _hoursController.text = '1';
        });
        _showSuccess('Absence marked successfully');
      } else {
        _showError('Failed to mark attendance');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _deleteSubject(String subjectId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/attendance/subject'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rollNumber': _rollController.text,
          'subjectId': subjectId,
        }),
      );

      if (response.statusCode == 200) {
        await _loadUserData();
        _showSuccess('Subject deleted');
      } else {
        _showError('Failed to delete subject');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _deleteAttendance(int attendanceId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/attendance/attendance'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rollNumber': _rollController.text,
          'attendanceId': attendanceId,
        }),
      );

      if (response.statusCode == 200) {
        await _loadUserData();
        _showSuccess('Attendance record deleted');
      } else {
        _showError('Failed to delete attendance');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _updateAttendance(int attendanceId, int newHours) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/attendance/update-status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'rollNumber': _rollController.text,
          'attendanceId': attendanceId,
          'newHours': newHours,
        }),
      );

      if (response.statusCode == 200) {
        await _loadUserData();
        _showSuccess('Attendance updated');
      } else {
        _showError('Failed to update attendance');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
      ),
    );
  }

  int _getMaxLeaveHours(double credits) => (credits * 15 * 0.25).floor();

  int _getCriticalCount() {
    return subjects.where((s) {
      final maxLeave = _getMaxLeaveHours(s['credits'].toDouble());
      return (s['hoursAbsent'] ?? 0) > maxLeave;
    }).length;
  }

  void _showEditDialog(Map<String, dynamic> entry) {
    final controller = TextEditingController(text: entry['hours'].toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardTheme.color,
        title: Text('Edit Absence', style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(entry['subjectName'], style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
            SizedBox(height: 12),
            TextField(
              controller: controller,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Hours',
                labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
          ),
          ElevatedButton(
            onPressed: () {
              _updateAttendance(entry['id'], int.parse(controller.text));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
            ),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Attendance Tracker'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  // Roll Number Card
                  Card(
                    color: Theme.of(context).cardTheme.color,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Student Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                          SizedBox(height: 12),
                          TextField(
                            controller: _rollController,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: InputDecoration(
                              labelText: 'Roll Number',
                              labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person, color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                          SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveRollNumber,
                              child: Text('Load Data'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                padding: EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (_rollController.text.isNotEmpty) ...[
                    SizedBox(height: 16),
                    
                    // Stats Cards
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            color: Theme.of(context).colorScheme.surface,
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Icon(Icons.book, color: Theme.of(context).colorScheme.primary, size: 32),
                                  SizedBox(height: 8),
                                  Text('${subjects.length}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                                  Text('Total Subjects', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Card(
                            color: Theme.of(context).colorScheme.surface,
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Column(
                                children: [
                                  Icon(Icons.warning, color: Colors.red, size: 32),
                                  SizedBox(height: 8),
                                  Text('${_getCriticalCount()}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red)),
                                  Text('Critical', style: TextStyle(color: Colors.red.shade700)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Mark Absence Card
                    Card(
                      color: Theme.of(context).cardTheme.color,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.add_circle, color: Theme.of(context).colorScheme.primary),
                                SizedBox(width: 8),
                                Text('Mark Absence', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                              ],
                            ),
                            SizedBox(height: 16),
                            
                            DropdownButtonFormField<String>(
                              value: selectedSubjectId,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              dropdownColor: Theme.of(context).cardTheme.color,
                              decoration: InputDecoration(
                                labelText: 'Select Subject',
                                labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.subject, color: Theme.of(context).colorScheme.primary),
                              ),
                              items: [
                                ...subjects.map((s) => DropdownMenuItem(
                                  value: s['id'],
                                  child: Text(s['name']),
                                )),
                                DropdownMenuItem(
                                  value: 'add_new',
                                  child: Row(
                                    children: [
                                      Icon(Icons.add, size: 16),
                                      SizedBox(width: 8),
                                      Text('Add New Subject...'),
                                    ],
                                  ),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedSubjectId = value;
                                  isAddingNew = value == 'add_new';
                                });
                              },
                            ),

                            if (isAddingNew) ...[
                              SizedBox(height: 16),
                              TextField(
                                controller: _subjectController,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                                decoration: InputDecoration(
                                  labelText: 'Subject Name',
                                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.book, color: Theme.of(context).colorScheme.primary),
                                ),
                              ),
                              SizedBox(height: 12),
                              TextField(
                                controller: _creditsController,
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                                decoration: InputDecoration(
                                  labelText: 'Credits',
                                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.credit_score, color: Theme.of(context).colorScheme.primary),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ],

                            SizedBox(height: 16),
                            TextField(
                              controller: _hoursController,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              decoration: InputDecoration(
                                labelText: 'Hours Absent',
                                labelStyle: TextStyle(color: Theme.of(context).colorScheme.secondary),
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.access_time, color: Theme.of(context).colorScheme.primary),
                              ),
                              keyboardType: TextInputType.number,
                            ),

                            SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _markAttendance,
                                icon: Icon(Icons.add),
                                label: Text('Mark Absence'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).colorScheme.primary,
                                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 16),

                    // Recent History
                    Card(
                      color: Theme.of(context).cardTheme.color,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.history, color: Theme.of(context).colorScheme.primary),
                                SizedBox(width: 8),
                                Text('Recent History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                              ],
                            ),
                            SizedBox(height: 12),
                            if (history.isEmpty)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text('No attendance records yet.', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                                ),
                              )
                            else
                              ...history.take(5).map((entry) => Card(
                                margin: EdgeInsets.only(bottom: 8),
                                color: Theme.of(context).colorScheme.surface,
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.red.shade100,
                                    child: Text('${entry['hours']}', style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                                  ),
                                  title: Text(entry['subjectName'], style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                  subtitle: Text(DateTime.parse(entry['date']).toString().split(' ')[0], style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.edit, color: Colors.blue),
                                        onPressed: () => _showEditDialog(entry),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _deleteAttendance(entry['id']),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 16),

                    // Subjects Overview
                    Card(
                      color: Theme.of(context).cardTheme.color,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.analytics, color: Theme.of(context).colorScheme.primary),
                                SizedBox(width: 8),
                                Text('Subjects Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.inversePrimary)),
                              ],
                            ),
                            SizedBox(height: 12),
                            if (subjects.isEmpty)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text('No subjects added yet.', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                                ),
                              )
                            else
                              ...subjects.map((subject) {
                                final maxLeave = _getMaxLeaveHours(subject['credits'].toDouble());
                                final absent = subject['hoursAbsent'] ?? 0;
                                final remaining = maxLeave - absent;
                                final isCritical = remaining < 0;
                                final percentage = ((maxLeave - absent) / maxLeave * 100).clamp(0, 100);
                                
                                return Card(
                                  margin: EdgeInsets.only(bottom: 12),
                                  color: isCritical ? Colors.red.shade50.withOpacity(0.3) : Theme.of(context).colorScheme.tertiary.withOpacity(0.1),
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(subject['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).colorScheme.onSurface)),
                                                  Text('${subject['credits']} credits', style: TextStyle(color: Theme.of(context).colorScheme.secondary)),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.delete, color: Colors.red),
                                              onPressed: () => _deleteSubject(subject['id']),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('$absent / $maxLeave hrs absent', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                            Text(
                                              remaining >= 0 ? '$remaining hrs left' : '${remaining.abs()} hrs over',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: isCritical ? Colors.red : Theme.of(context).colorScheme.tertiary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        LinearProgressIndicator(
                                          value: percentage / 100,
                                          backgroundColor: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            isCritical ? Colors.red : Color(0xFF4CAF50),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
