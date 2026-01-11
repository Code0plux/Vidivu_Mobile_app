import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../../constant/api_url.dart';
import 'senior_experience_detail.dart';

const String API_BASE_URL = ApiUrl.baseUrl;

class SeniorExperiencesPage extends StatefulWidget {
  const SeniorExperiencesPage({super.key});

  @override
  State<SeniorExperiencesPage> createState() => _SeniorExperiencesPageState();
}

class _SeniorExperiencesPageState extends State<SeniorExperiencesPage> {
  List roadmaps = [];
  bool loading = true;
  String? error;

  String search = '';
  String domain = 'all';
  Timer? _debounceTimer;

  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> domainOptions = [
    {'value': 'all', 'label': 'All Domains'},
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
    fetchRoadmaps();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchRoadmaps() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final uri = Uri.parse(
        '$API_BASE_URL/api/roadmaps/all${domain != 'all' ? '?domain=$domain' : ''}',
      );

      print('Making request to: $uri'); // Debug log

      final response = await http.get(uri);

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        List fetched = data['data'];

        if (search.isNotEmpty) {
          final q = search.toLowerCase();
          fetched = fetched.where((r) {
            return r['name'].toLowerCase().contains(q) ||
                r['company'].toLowerCase().contains(q) ||
                r['technologies'].toLowerCase().contains(q) ||
                r['preparation'].toLowerCase().contains(q);
          }).toList();
        }

        setState(() {
          roadmaps = fetched;
        });
      } else {
        throw Exception('API returned failure: ${data['message'] ?? 'Unknown error'}');
      }
    } catch (e) {
      print('Error fetching roadmaps: $e'); // Debug log
      setState(() {
        error = 'Failed to fetch senior experiences: $e';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  void onSearchChanged(String value) {
    search = value;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      fetchRoadmaps();
    });
  }

  void onDomainChanged(String value) {
    domain = value;
    fetchRoadmaps();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Senior Experiences'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildFilters(),
            const SizedBox(height: 16),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: 'Search by name, company, or technologies...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: domain,
          items: domainOptions
              .map((e) => DropdownMenuItem(
                    value: e['value'],
                    child: Text(e['label']!),
                  ))
              .toList(),
          onChanged: (val) => onDomainChanged(val!),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.filter_list),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Text(error!, style: const TextStyle(color: Colors.red)),
      );
    }
    if (roadmaps.isEmpty) {
      return const Center(child: Text('No experiences found'));
    }
    return ListView.builder(
      itemCount: roadmaps.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: RoadmapCard(roadmap: roadmaps[index], index: index),
        );
      },
    );
  }
}

class RoadmapCard extends StatelessWidget {
  final Map roadmap;
  final int index;

  const RoadmapCard({super.key, required this.roadmap, required this.index});

  Future<void> _launch(String url) async {
    try {
      if (url.isEmpty) return;
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      print('Error launching URL: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SeniorExperienceDetailPage(roadmap: roadmap),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                roadmap['name'],
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                roadmap['company'],
                style: TextStyle(color: Theme.of(context).colorScheme.secondary),
              ),
              const SizedBox(height: 12),

              Text('Technologies',
                  style: Theme.of(context).textTheme.labelLarge),
              Text(
                roadmap['technologies'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),
              Text('Preparation Strategy',
                  style: Theme.of(context).textTheme.labelLarge),
              Text(
                roadmap['preparation'],
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _launch(roadmap['linkedin']),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.link),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _launch(roadmap['github']),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.code),
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}