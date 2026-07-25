import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../constant/api_url.dart';

class UploadProjectPage extends StatefulWidget {
  const UploadProjectPage({super.key});

  @override
  State<UploadProjectPage> createState() => _UploadProjectPageState();
}

class _UploadProjectPageState extends State<UploadProjectPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _seniorNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _githubController = TextEditingController();
  final _deployedLinkController = TextEditingController();

  String _domain = 'Web Development';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _seniorNameController.dispose();
    _descriptionController.dispose();
    _githubController.dispose();
    _deployedLinkController.dispose();
    super.dispose();
  }

  Future<void> _submitProject() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final body = {
        'name': _nameController.text.trim(),
        'seniorName': _seniorNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'domain': _domain,
        'github': _githubController.text.trim(),
        'deployedLink': _deployedLinkController.text.trim(),
      };

      print('Request Body: $body');

      final response = await http.post(
        Uri.parse('${ApiUrl.baseUrl}/api/projects'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project uploaded successfully!')),
          );
          _formKey.currentState!.reset();
          setState(() => _domain = 'Web Development');
        }
      } else {
        String errorMessage = 'Failed to upload project';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map) {
            errorMessage = errorData['error'] ?? errorData['message'] ?? errorMessage;
            if (errorMessage.contains('validation failed:')) {
              errorMessage = errorMessage.split('validation failed:').last.trim();
            }
          }
        } catch (_) {
          if (response.body.isNotEmpty && response.body.length < 200) {
            errorMessage = response.body;
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Catch Block Exception: $e');
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.startsWith('Exception: ')) {
          errorMsg = errorMsg.substring(11);
        }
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
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Project')),
      body: _isSubmitting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Project Name *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _seniorNameController,
                      decoration: const InputDecoration(
                        labelText: 'Your Name *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _domain,
                      decoration: const InputDecoration(
                        labelText: 'Domain *',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Web Development', child: Text('Web Development')),
                        DropdownMenuItem(value: 'Mobile Development', child: Text('Mobile Development')),
                        DropdownMenuItem(value: 'Machine Learning', child: Text('Machine Learning')),
                        DropdownMenuItem(value: 'Blockchain', child: Text('Blockchain')),
                        DropdownMenuItem(value: 'IoT', child: Text('IoT')),
                        DropdownMenuItem(value: 'Data Science', child: Text('Data Science')),
                        DropdownMenuItem(value: 'AI', child: Text('AI')),
                        DropdownMenuItem(value: 'Cybersecurity', child: Text('Cybersecurity')),
                        DropdownMenuItem(value: 'Cloud Computing', child: Text('Cloud Computing')),
                        DropdownMenuItem(value: 'DevOps', child: Text('DevOps')),
                        DropdownMenuItem(value: 'Game Development', child: Text('Game Development')),
                        DropdownMenuItem(value: 'UI/UX Design', child: Text('UI/UX Design')),
                      ],
                      onChanged: (v) => setState(() => _domain = v!),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _githubController,
                      decoration: const InputDecoration(
                        labelText: 'GitHub URL *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _deployedLinkController,
                      decoration: const InputDecoration(
                        labelText: 'Deployed Link (Optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitProject,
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
