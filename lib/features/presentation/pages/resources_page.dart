import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

import '../../../constant/semester_model.dart';
import '../../../constant/api_url.dart';

class ResourcesPage extends StatefulWidget {
  final String feature;
  const ResourcesPage({super.key, required this.feature});

  @override
  State<ResourcesPage> createState() => _ResourcesPageState();
}

class _ResourcesPageState extends State<ResourcesPage> with TickerProviderStateMixin {
  List<Semester> semesters = [];
  int activeSemester = 0; 
  Map<String, bool> expandedSubjects = {};
  bool isLoading = true;
  bool hasError = false;

  final String apiUrl = ApiUrl.baseUrl;

  @override
  void initState() {
    super.initState();
    fetchSemesters();
  }

  Future<void> fetchSemesters() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final uri = Uri.parse("$apiUrl/api/semesters");
      debugPrint("Calling: $uri");
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      debugPrint("Status: ${res.statusCode}");
      debugPrint("Body: ${res.body.substring(0, res.body.length > 300 ? 300 : res.body.length)}");

      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List<dynamic>;
        final parsed = data.map((e) => Semester.fromJson(e as Map<String, dynamic>)).toList();

        setState(() {
          semesters = parsed;
          isLoading = false;
          if (semesters.isNotEmpty && activeSemester == 0) activeSemester = semesters.first.semId;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  String formatDate(DateTime? d) {
    if (d == null) return '';
    return DateFormat.yMMMd().format(d);
  }

  IconData getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'pptx':
      case 'ppt':
        return Icons.slideshow;
      case 'docx':
      case 'doc':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (!await canLaunchUrl(uri)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot open link')));
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.feature),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? const _LoadingView(key: ValueKey('loading'))
              : hasError
                  ? _ErrorView(onRetry: fetchSemesters, key: const ValueKey('error'))
                  : _ContentView(
                      key: const ValueKey('content'),
                      semesters: semesters,
                      activeSemester: activeSemester,
                      onSemesterTap: (id) => setState(() => activeSemester = id),
                      expandedSubjects: expandedSubjects,
                      toggleExpanded: (key) => setState(() => expandedSubjects[key] = !(expandedSubjects[key] ?? false)),
                      formatDate: formatDate,
                      getFileIcon: getFileIcon,
                      openUrl: _openUrl,
                    ),
        ),
      ),
      backgroundColor: Colors.white,
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: Colors.green),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({Key? key, required this.onRetry}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Failed to load data', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        )
      ]),
    );
  }
}

class _ContentView extends StatelessWidget {
  final List<Semester> semesters;
  final int activeSemester;
  final void Function(int) onSemesterTap;
  final Map<String, bool> expandedSubjects;
  final void Function(String) toggleExpanded;
  final String Function(DateTime?) formatDate;
  final IconData Function(String) getFileIcon;
  final Future<void> Function(String) openUrl;

  const _ContentView({
    Key? key,
    required this.semesters,
    required this.activeSemester,
    required this.onSemesterTap,
    required this.expandedSubjects,
    required this.toggleExpanded,
    required this.formatDate,
    required this.getFileIcon,
    required this.openUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentSemester = semesters.firstWhere((s) => s.semId == activeSemester, orElse: () => semesters.first);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFDDF6D2), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
                child: const Text('🎓', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Academic Resources', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.green.shade900)),
                const SizedBox(height: 4),
                const Text('Study materials and question papers', style: TextStyle(color: Colors.black54)),
              ]),
            ],
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: semesters.map((s) {
                final selected = s.semId == activeSemester;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(s.name, style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    selected: selected,
                    onSelected: (_) => onSemesterTap(s.semId),
                    selectedColor: Colors.green.shade800,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: selected ? Colors.green.shade900 : Colors.grey.shade300),
                    labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
                    shadowColor: Colors.grey.withOpacity(0.2),
                    elevation: selected ? 4 : 1,
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),
          if (currentSemester.subjects.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30),
                child: Text('No subjects available for ${currentSemester.name}', style: const TextStyle(color: Colors.black54)),
              ),
            ),
          ...currentSemester.subjects.map((sub) {
            final key = "${currentSemester.semId}-${sub.id}";
            final expanded = expandedSubjects[key] ?? false;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => toggleExpanded(key),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(10)),
                              child: const Text('📚', style: TextStyle(fontSize: 20)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(sub.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(sub.code, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text('${sub.materials.length} Materials', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                              const SizedBox(height: 6),
                              Text('${sub.questionPapers.length} Papers', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                            ]),
                            const SizedBox(width: 8),
                            AnimatedRotation(
                              turns: expanded ? 0.5 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(expanded ? Icons.expand_less : Icons.expand_more, color: Colors.grey[700]),
                            )
                          ],
                        ),
                      ),
                    ),
                    if (expanded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
                        child: Column(
                          children: [
                            // Materials Section
                            _SectionHeader(title: 'Study Materials', icon: Icons.file_copy),
                            const SizedBox(height: 8),
                            if (sub.materials.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text('No materials available', style: TextStyle(color: Colors.black54)),
                              ),
                            ...sub.materials.map((m) => _FileRow(
                                  file: m,
                                  formatDate: formatDate,
                                  getFileIcon: getFileIcon,
                                  openUrl: openUrl,
                                )),

                            const SizedBox(height: 12),
                            _SectionHeader(title: 'Question Papers', icon: Icons.library_books),
                            const SizedBox(height: 8),
                            if (sub.questionPapers.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Text('No question papers available', style: TextStyle(color: Colors.black54)),
                              ),
                            ...sub.questionPapers.map((p) => _FileRow(
                                  file: p,
                                  formatDate: formatDate,
                                  getFileIcon: getFileIcon,
                                  openUrl: openUrl,
                                )),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon, Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: Colors.green),
      const SizedBox(width: 8),
      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    ]);
  }
}

class _FileRow extends StatelessWidget {
  final ResourceFile file;
  final String Function(DateTime?) formatDate;
  final IconData Function(String) getFileIcon;
  final Future<void> Function(String) openUrl;

  const _FileRow({
    required this.file,
    required this.formatDate,
    required this.getFileIcon,
    required this.openUrl,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[];
    if (file.date != null) subtitleParts.add(formatDate(file.date));
    if (file.uploadedBy != null && file.uploadedBy!.isNotEmpty) subtitleParts.add('by ${file.uploadedBy}');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.green[50], child: Icon(getFileIcon(file.type), color: Colors.green)),
        title: Text(file.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitleParts.isNotEmpty ? Text(subtitleParts.join(' • '), style: const TextStyle(fontSize: 12, color: Colors.black54)) : null,
        trailing: ElevatedButton.icon(
          onPressed: () async => await openUrl(file.url),
          icon: const Icon(Icons.download),
          label: const Text('Download'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700], padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
        ),
      ),
    );
  }
}
