import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../constant/api_url.dart';
import '../../../auth/data/token_service.dart';

class SeniorHomePage extends StatefulWidget {
  const SeniorHomePage({super.key});

  @override
  State<SeniorHomePage> createState() => _SeniorHomePageState();
}

class _SeniorHomePageState extends State<SeniorHomePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _technologiesController = TextEditingController();
  final _preparationController = TextEditingController();
  final _adviceController = TextEditingController();

  String _selectedDomain = 'frontend';
  File? _resumeFile;
  String? _resumeFileName;
  bool _isSubmitting = false;
  bool _isLoading = true;
  bool _isSenior = false;

  final List<Map<String, String>> _domains = [
    {'value': 'frontend', 'label': 'Frontend Development'},
    {'value': 'backend', 'label': 'Backend Development'},
    {'value': 'fullstack', 'label': 'Full Stack Development'},
    {'value': 'mobile', 'label': 'Mobile Development'},
    {'value': 'devops', 'label': 'DevOps Engineering'},
    {'value': 'data-science', 'label': 'Data Science'},
    {'value': 'machine-learning', 'label': 'Machine Learning'},
    {'value': 'cybersecurity', 'label': 'Cybersecurity'},
    {'value': 'cloud', 'label': 'Cloud Computing'},
    {'value': 'blockchain', 'label': 'Blockchain'},
    {'value': 'game-dev', 'label': 'Game Development'},
    {'value': 'ui-ux', 'label': 'UI/UX Design'},
    {'value': 'product-management', 'label': 'Product Management'},
    {'value': 'qa-testing', 'label': 'QA Testing'},
    {'value': 'other', 'label': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final role = await TokenService.getUserRole();
    setState(() {
      _isSenior = role == 'senior';
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _technologiesController.dispose();
    _preparationController.dispose();
    _adviceController.dispose();
    super.dispose();
  }

  Future<void> _pickResume() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _resumeFile = File(result.files.single.path!);
        _resumeFileName = result.files.single.name;
      });
    }
  }

  Future<void> _submitRoadmap() async {
    if (!_formKey.currentState!.validate()) return;
    if (_resumeFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload your resume')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiUrl.baseUrl}/api/roadmaps/submit'),
      );

      request.fields['name'] = _nameController.text.trim();
      request.fields['company'] = _companyController.text.trim();
      request.fields['linkedin'] = _linkedinController.text.trim();
      request.fields['github'] = _githubController.text.trim();
      request.fields['domain'] = _selectedDomain;
      request.fields['technologies'] = _technologiesController.text.trim();
      request.fields['preparation'] = _preparationController.text.trim();
      request.fields['advice'] = _adviceController.text.trim();

      request.files.add(
        await http.MultipartFile.fromPath('resume', _resumeFile!.path),
      );

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Response Status: ${response.statusCode}');
      print('Response Body: $responseBody');

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Roadmap submitted successfully!')),
          );
          _formKey.currentState!.reset();
          setState(() {
            _resumeFile = null;
            _resumeFileName = null;
          });
        }
      } else {
        String errorMessage = 'Failed to submit. Please check your LinkedIn and GitHub URLs.';
        try {
          final errorData = jsonDecode(responseBody);
          print('Parsed Error Data: $errorData');
          if (errorData is Map) {
            errorMessage = errorData['error'] ?? errorData['message'] ?? errorMessage;
            // Clean up technical prefixes
            if (errorMessage.contains('validation failed:')) {
              errorMessage = errorMessage.split('validation failed:').last.trim();
            }
          }
        } catch (e) {
          print('JSON Parse Error: $e');
          if (responseBody.isNotEmpty && responseBody.length < 200) {
            errorMessage = responseBody;
          }
        }
        print('Final Error Message: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Catch Block Exception: $e');
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
        print('Display Error Message: $errorMsg');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_isSenior) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Text('This page is only accessible to senior users.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Share Your Experience'),
      ),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _companyController,
                      decoration: const InputDecoration(
                        labelText: 'Company',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _linkedinController,
                      decoration: const InputDecoration(
                        labelText: 'LinkedIn URL *',
                        hintText: 'https://linkedin.com/in/username',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _githubController,
                      decoration: const InputDecoration(
                        labelText: 'GitHub URL *',
                        hintText: 'https://github.com/username',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _selectedDomain,
                      decoration: const InputDecoration(
                        labelText: 'Domain *',
                        border: OutlineInputBorder(),
                      ),
                      items: _domains
                          .map((d) => DropdownMenuItem(
                                value: d['value'],
                                child: Text(d['label']!),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedDomain = v!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _technologiesController,
                      decoration: const InputDecoration(
                        labelText: 'Technologies Used *',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _preparationController,
                      decoration: const InputDecoration(
                        labelText: 'Preparation Strategy *',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _adviceController,
                      decoration: const InputDecoration(
                        labelText: 'Advice for Juniors',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pickResume,
                      icon: const Icon(Icons.upload_file),
                      label: Text(_resumeFileName ?? 'Upload Resume (PDF) *'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitRoadmap,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Submit'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
