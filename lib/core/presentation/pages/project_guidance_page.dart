import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:vidivu_app/constant/api_url.dart';
import 'package:vidivu_app/auth/data/token_service.dart';
import 'package:url_launcher/url_launcher.dart';

class ProjectGuidancePage extends StatefulWidget {
  const ProjectGuidancePage({super.key});

  @override
  State<ProjectGuidancePage> createState() => _ProjectGuidancePageState();
}

class _ProjectGuidancePageState extends State<ProjectGuidancePage> {
  List<dynamic> projects = [];
  bool isLoading = true;
  String? selectedDomain;

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() => isLoading = true);
    try {
      final token = await TokenService.getToken();
      final uri = Uri.parse('${ApiUrl.baseUrl}/api/projects').replace(
        queryParameters: {
          if (selectedDomain != null) 'domain': selectedDomain,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          projects = data['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Guidance'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                selectedDomain = value == 'clear' ? null : value;
              });
              _fetchProjects();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Web Development', child: Text('Web Development')),
              const PopupMenuItem(value: 'Mobile Development', child: Text('Mobile Development')),
              const PopupMenuItem(value: 'Data Science', child: Text('Data Science')),
              const PopupMenuItem(value: 'Machine Learning', child: Text('Machine Learning')),
              const PopupMenuItem(value: 'AI', child: Text('AI')),
              const PopupMenuItem(value: 'Cybersecurity', child: Text('Cybersecurity')),
              const PopupMenuItem(value: 'Cloud Computing', child: Text('Cloud Computing')),
              const PopupMenuItem(value: 'DevOps', child: Text('DevOps')),
              const PopupMenuItem(value: 'Blockchain', child: Text('Blockchain')),
              const PopupMenuItem(value: 'Game Development', child: Text('Game Development')),
              const PopupMenuItem(value: 'UI/UX Design', child: Text('UI/UX Design')),
              const PopupMenuItem(value: 'IoT', child: Text('IoT')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'clear', child: Text('Clear Filter')),
            ],
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : projects.isEmpty
              ? const Center(child: Text('No projects found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(project['name']),
                        subtitle: Text('${project['domain']} • by ${project['seniorName']}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showProjectDetails(project),
                      ),
                    );
                  },
                ),
    );
  }

  void _showProjectDetails(dynamic project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: scrollController,
            children: [
              Text(
                project['name'],
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Chip(label: Text(project['domain'])),
              const SizedBox(height: 8),
              Text('By: ${project['seniorName']}', style: const TextStyle(fontStyle: FontStyle.italic)),
              const SizedBox(height: 16),
              const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(project['description']),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _launchUrl(project['github']),
                icon: const Icon(Icons.code),
                label: const Text('View on GitHub'),
              ),
              if (project['deployedLink'] != null) ...[
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _launchUrl(project['deployedLink']),
                  icon: const Icon(Icons.launch),
                  label: const Text('View Live Demo'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
