import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:vidivu_app/constant/api_url.dart';
import 'package:vidivu_app/auth/data/token_service.dart';

class ProblemSolvingPage extends StatefulWidget {
  const ProblemSolvingPage({super.key});

  @override
  State<ProblemSolvingPage> createState() => _ProblemSolvingPageState();
}

class _ProblemSolvingPageState extends State<ProblemSolvingPage> {
  List<dynamic> problems = [];
  bool isLoading = true;
  String? selectedDifficulty;
  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    _fetchProblems();
  }

  Future<void> _fetchProblems() async {
    setState(() => isLoading = true);
    try {
      final token = await TokenService.getToken();
      final uri = Uri.parse('${ApiUrl.baseUrl}/api/problems').replace(
        queryParameters: {
          if (selectedDifficulty != null) 'difficulty': selectedDifficulty,
          if (selectedCategory != null) 'category': selectedCategory,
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
          problems = data['data'];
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
        title: const Text('Problem Solving'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                if (value.contains('difficulty:')) {
                  selectedDifficulty = value.split(':')[1];
                } else if (value.contains('category:')) {
                  selectedCategory = value.split(':')[1];
                } else if (value == 'clear') {
                  selectedDifficulty = null;
                  selectedCategory = null;
                }
              });
              _fetchProblems();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'difficulty:Easy', child: Text('Easy')),
              const PopupMenuItem(value: 'difficulty:Medium', child: Text('Medium')),
              const PopupMenuItem(value: 'difficulty:Hard', child: Text('Hard')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'category:topics', child: Text('Topics')),
              const PopupMenuItem(value: 'category:company', child: Text('Company')),
              const PopupMenuItem(value: 'category:language', child: Text('Language')),
              const PopupMenuItem(value: 'category:domain', child: Text('Domain')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'clear', child: Text('Clear Filters')),
            ],
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : problems.isEmpty
              ? const Center(child: Text('No problems found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: problems.length,
                  itemBuilder: (context, index) {
                    final problem = problems[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(problem['title']),
                        subtitle: Text(
                          '${problem['difficulty']} • ${problem['subCategory']}',
                          style: TextStyle(
                            color: _getDifficultyColor(problem['difficulty']),
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showProblemDetails(problem),
                      ),
                    );
                  },
                ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Colors.green;
      case 'Medium':
        return Colors.orange;
      case 'Hard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showProblemDetails(dynamic problem) {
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
                problem['title'],
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(problem['difficulty']),
                backgroundColor: _getDifficultyColor(problem['difficulty']).withOpacity(0.2),
              ),
              const SizedBox(height: 16),
              const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(problem['description']),
              if (problem['tags'] != null && problem['tags'].isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (problem['tags'] as List)
                      .map((tag) => Chip(label: Text(tag)))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
