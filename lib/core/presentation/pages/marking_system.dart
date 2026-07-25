import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vidivu_app/auth/data/token_service.dart';
import 'package:vidivu_app/constant/api_url.dart';

class Course {
  String id, name, grade;
  double credits;
  int gradePoints;

  Course({
    required this.id,
    required this.name,
    required this.credits,
    required this.grade,
    required this.gradePoints,
  });

  factory Course.fromJson(Map<String, dynamic> json) => Course(
        id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: json['course_name']?.toString() ?? json['name']?.toString() ?? '',
        credits: double.tryParse(json['credits']?.toString() ?? '0') ?? 0.0,
        grade: json['grade']?.toString() ?? 'A',
        gradePoints: int.tryParse(json['grade_points']?.toString() ?? '8') ?? 8,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'course_name': name,
        'course_code': name, // Use name as course_code
        'credits': credits,
        'grade': grade,
        'grade_points': gradePoints,
      };
}

class Semester {
  int number;
  List<Course> courses;

  Semester({required this.number, required this.courses});

  factory Semester.fromJson(Map<String, dynamic> json) => Semester(
        number: json['semester_number'] ?? 1,
        courses: (json['courses'] as List?)?.map((c) => Course.fromJson(c)).toList() ?? [],
      );

  Map<String, dynamic> toJson() => {
        'semester_number': number,
        'courses': courses.map((c) => c.toJson()).toList(),
      };
}

class Student {
  String registrationNo, name;
  List<Semester> semesters;

  Student({required this.registrationNo, required this.name, required this.semesters});

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        registrationNo: json['registration_no'] ?? '',
        name: json['name'] ?? '',
        semesters: (json['semesters'] as List?)?.map((s) => Semester.fromJson(s)).toList() ?? [],
      );

  Map<String, dynamic> toJson() => {
        'registration_no': registrationNo,
        'name': name,
        'semesters': semesters.map((s) => s.toJson()).toList(),
      };
}

class MarkingApi {
  static const String baseUrl = ApiUrl.baseUrl + '/api';

  static Future<Map<String, String>> _getHeaders() async {
    final token = await TokenService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Student> getStudentData() async {
    final response = await http.get(
      Uri.parse('$baseUrl/students/scores'),
      headers: await _getHeaders(),
    );
    if (response.statusCode == 200) {
      return Student.fromJson(jsonDecode(response.body)['data']);
    }
    throw Exception('Failed to load data');
  }

  static Future<void> saveStudentData(Student student) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/students/scores'),
        headers: await _getHeaders(),
        body: jsonEncode(student.toJson()),
      );
      print('Save response status: ${response.statusCode}');
      print('Save response body: ${response.body}');
      
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Server returned ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('Save error: $e');
      throw Exception('Failed to save data: $e');
    }
  }
}

class MarkingSystemPage extends StatefulWidget {
  @override
  State<MarkingSystemPage> createState() => _MarkingSystemPageState();
}

class _MarkingSystemPageState extends State<MarkingSystemPage> {
  final _regController = TextEditingController();
  final _nameController = TextEditingController();

  Student? student;
  int activeSemester = 1;
  List<int> selectedSemesters = [1];
  bool isLoading = false;

  static const gradeOptions = [
    {'grade': 'O', 'points': 10},
    {'grade': 'A+', 'points': 9},
    {'grade': 'A', 'points': 8},
    {'grade': 'B+', 'points': 7},
    {'grade': 'B', 'points': 6},
    {'grade': 'C', 'points': 5},
    {'grade': 'U', 'points': 0},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _regController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      student = await MarkingApi.getStudentData();
      _regController.text = student!.registrationNo;
      _nameController.text = student!.name;
      selectedSemesters = student!.semesters.map((s) => s.number).toList();
      if (selectedSemesters.isEmpty) selectedSemesters = [1];
    } catch (e) {
      student = Student(registrationNo: '', name: '', semesters: []);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load: $e')),
        );
      }
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _saveData() async {
    if (student == null) return;
    student!.registrationNo = _regController.text;
    student!.name = _nameController.text;

    setState(() => isLoading = true);
    try {
      await MarkingApi.saveStudentData(student!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
    if (mounted) setState(() => isLoading = false);
  }

  Semester _getSemester(int number) {
    final existing = student!.semesters.firstWhere(
      (s) => s.number == number,
      orElse: () {
        final newSem = Semester(number: number, courses: []);
        student!.semesters.add(newSem);
        return newSem;
      },
    );
    return existing;
  }

  void _addCourse() {
    final course = Course(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'New Subject',
      credits: 3.0,
      grade: 'A',
      gradePoints: 8,
    );
    _getSemester(activeSemester).courses.add(course);
    setState(() {});
  }

  void _updateCourse(String id, String field, dynamic value) {
    final semester = _getSemester(activeSemester);
    final course = semester.courses.firstWhere((c) => c.id == id);
    
    switch (field) {
      case 'name':
        course.name = value;
        break;
      case 'credits':
        course.credits = double.tryParse(value.toString()) ?? 0;
        break;
      case 'grade':
        course.grade = value;
        course.gradePoints = gradeOptions.firstWhere((g) => g['grade'] == value)['points'] as int;
        break;
    }
  }

  void _removeCourse(String id) {
    final semester = _getSemester(activeSemester);
    semester.courses.removeWhere((c) => c.id == id);
    setState(() {});
  }

  double _calculateGPA(int sem) {
    final courses = _getSemester(sem).courses.where((c) => c.grade != 'U');
    if (courses.isEmpty) return 0;
    final credits = courses.fold(0.0, (s, c) => s + c.credits);
    final points = courses.fold(0.0, (s, c) => s + c.credits * c.gradePoints);
    return credits == 0 ? 0 : points / credits;
  }

  double _calculateCGPA() {
    final all = selectedSemesters.expand((s) => _getSemester(s).courses).where((c) => c.grade != 'U');
    if (all.isEmpty) return 0;
    final credits = all.fold(0.0, (s, c) => s + c.credits);
    final points = all.fold(0.0, (s, c) => s + c.credits * c.gradePoints);
    return credits == 0 ? 0 : points / credits;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('CGPA Calculator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveData,
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              // Student Info
              Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Student Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _regController,
                    decoration: const InputDecoration(
                      labelText: 'Registration Number',
                      prefixIcon: Icon(Icons.badge),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Semester Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Semester', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 8,
                      children: List.generate(4, (index) {
                        final sem = index + 1;
                        return FilterChip(
                          label: Text('Sem $sem'),
                          selected: activeSemester == sem,
                          onSelected: (selected) {
                            setState(() {
                              activeSemester = sem;
                              if (!selectedSemesters.contains(sem)) {
                                selectedSemesters.add(sem);
                              }
                            });
                          },
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Courses
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Semester $activeSemester Courses', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(
                        onPressed: _addCourse,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Course'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  if (_getSemester(activeSemester).courses.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No courses added yet.'),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _getSemester(activeSemester).courses.length,
                      itemBuilder: (context, index) {
                        final course = _getSemester(activeSemester).courses[index];
                        return Container(
                          key: ValueKey(course.id),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextFormField(
                                initialValue: course.name,
                                decoration: const InputDecoration(
                                  labelText: 'Course Name',
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) => _updateCourse(course.id, 'name', value),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextFormField(
                                      initialValue: course.credits.toString(),
                                      decoration: const InputDecoration(
                                        labelText: 'Credits',
                                        border: OutlineInputBorder(),
                                      ),
                                      keyboardType: TextInputType.number,
                                      onChanged: (value) => _updateCourse(course.id, 'credits', value),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 3,
                                    child: DropdownButtonFormField<String>(
                                      value: course.grade,
                                      decoration: const InputDecoration(
                                        labelText: 'Grade',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: gradeOptions
                                          .map((grade) => DropdownMenuItem(
                                                value: grade['grade'] as String,
                                                child: Text('${grade['grade']} (${grade['points']})'),
                                              ))
                                          .toList(),
                                      onChanged: (value) => _updateCourse(course.id, 'grade', value),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _removeCourse(course.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // GPA Display
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text('Semester GPA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        _calculateGPA(activeSemester).toStringAsFixed(2),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Overall CGPA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        _calculateCGPA().toStringAsFixed(2),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }
}