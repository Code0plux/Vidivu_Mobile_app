import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'dart:convert';
import '../../../constant/api_url.dart';

class UploadResourcePage extends StatefulWidget {
  const UploadResourcePage({super.key});

  @override
  State<UploadResourcePage> createState() => _UploadResourcePageState();
}

class _UploadResourcePageState extends State<UploadResourcePage> {
  int _selectedSemester = 1;
  String? _selectedSubjectId;
  String _resourceType = 'materials';
  File? _file;
  String? _fileName;
  bool _isSubmitting = false;
  bool _isLoadingSubjects = false;
  List<dynamic> _subjects = [];

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    setState(() => _isLoadingSubjects = true);
    try {
      final response = await http.get(
        Uri.parse('${ApiUrl.baseUrl}/api/semesters'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> semesters = jsonDecode(response.body);
        final semester = semesters.firstWhere(
          (s) => s['semId'] == _selectedSemester,
          orElse: () => null,
        );
        
        setState(() {
          _subjects = semester != null ? (semester['subjects'] ?? []) : [];
          _selectedSubjectId = _subjects.isNotEmpty ? _subjects[0]['_id'] : null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading subjects: $e')),
        );
      }
    } finally {
      setState(() => _isLoadingSubjects = false);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'pptx'],
    );

    if (result != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _fileName = result.files.single.name;
      });
    }
  }

  Future<void> _uploadResource() async {
    if (_file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file')),
      );
      return;
    }

    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a subject')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${ApiUrl.baseUrl}/api/upload/$_selectedSemester/$_selectedSubjectId/$_resourceType',
        ),
      );

      final ext = _fileName!.split('.').last.toLowerCase();
      final contentType = ext == 'pdf' ? 'application/pdf' : 
                         ext == 'docx' ? 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' :
                         'application/vnd.openxmlformats-officedocument.presentationml.presentation';

      request.files.add(
        await http.MultipartFile.fromPath(
          'file', 
          _file!.path,
          contentType: MediaType.parse(contentType),
        ),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resource uploaded successfully!')),
          );
          setState(() {
            _file = null;
            _fileName = null;
          });
        }
      } else {
        throw Exception('Failed: $responseBody');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Resource')),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<int>(
                    value: _selectedSemester,
                    decoration: const InputDecoration(
                      labelText: 'Semester *',
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(
                      3,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('Semester ${i + 1}'),
                      ),
                    ),
                    onChanged: (v) {
                      setState(() {
                        _selectedSemester = v!;
                        _selectedSubjectId = null;
                      });
                      _loadSubjects();
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_isLoadingSubjects)
                    const Center(child: CircularProgressIndicator())
                  else if (_subjects.isEmpty)
                    const Text('No subjects found for this semester')
                  else
                    DropdownButtonFormField<String>(
                      value: _selectedSubjectId,
                      decoration: const InputDecoration(
                        labelText: 'Subject *',
                        border: OutlineInputBorder(),
                      ),
                      items: _subjects
                          .map<DropdownMenuItem<String>>((s) => DropdownMenuItem<String>(
                                value: s['_id'] as String,
                                child: Text(s['name'] as String),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedSubjectId = v),
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _resourceType,
                    decoration: const InputDecoration(
                      labelText: 'Resource Type *',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'materials',
                        child: Text('Study Material'),
                      ),
                      DropdownMenuItem(
                        value: 'questionPapers',
                        child: Text('Question Paper'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _resourceType = v!),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: Text(_fileName ?? 'Select File (PDF, DOCX, PPTX) *'),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _uploadResource,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Upload'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
