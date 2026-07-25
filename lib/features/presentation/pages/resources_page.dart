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

class _ResourcesPageState extends State<ResourcesPage> {
  List<Semester> semesters = [];
  int activeSemester = 0;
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
      final res = await http.get(uri).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final data = json.decode(res.body) as List<dynamic>;
        final parsed =
            data.map((e) => Semester.fromJson(e as Map<String, dynamic>)).toList();

        setState(() {
          semesters = parsed..sort((a, b) => a.semId.compareTo(b.semId));
          isLoading = false;
          if (semesters.isNotEmpty && activeSemester == 0) {
            activeSemester = 1;
          }
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (_) {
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

  Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.platformDefault)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open file")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
   return Scaffold(
  body: AnimatedSwitcher(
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
                formatDate: formatDate,
                getFileIcon: getFileIcon,
                openUrl: openUrl,
              ),
  ),
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
);


  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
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
        )
      ]),
    );
  }
}

class _ContentView extends StatelessWidget {
  final List<Semester> semesters;
  final int activeSemester;
  final void Function(int) onSemesterTap;
  final String Function(DateTime?) formatDate;
  final IconData Function(String) getFileIcon;
  final Future<void> Function(String) openUrl;

  const _ContentView({
    Key? key,
    required this.semesters,
    required this.activeSemester,
    required this.onSemesterTap,
    required this.formatDate,
    required this.getFileIcon,
    required this.openUrl,
  }) : super(key: key);

@override
Widget build(BuildContext context) {
  final semester = semesters.firstWhere(
    (s) => s.semId == activeSemester,
    orElse: () => semesters.first,
  );

  return SafeArea(
    bottom: false,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      children: [
        // --- CUSTOM TOP BAR ---
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 6),
            Text(
              "Academic Resources",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // --- HEADER ---
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 30,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Academic Resources",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Study materials & question papers",
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),

    // ----- SEMESTER CHIPS -----
    SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: semesters.map((s) {
              final selected = s.semId == activeSemester;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      s.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  selected: selected,
                  selectedColor: Theme.of(context).colorScheme.primary,
                  onSelected: (_) => onSemesterTap(s.semId),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 20),

        ...semester.subjects.map(
          (sub) => SubjectCard(
            key: ValueKey(sub.id),
            sub: sub,
            formatDate: formatDate,
            getFileIcon: getFileIcon,
            openUrl: openUrl,
          ),
        ),
      ],
    ),
  );
  }
}

class SubjectCard extends StatefulWidget {
  final Subject sub;
  final String Function(DateTime?) formatDate;
  final IconData Function(String) getFileIcon;
  final Future<void> Function(String) openUrl;

  const SubjectCard({
    super.key,
    required this.sub,
    required this.formatDate,
    required this.getFileIcon,
    required this.openUrl,
  });

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final sub = widget.sub;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Material(
          color: Theme.of(context).cardTheme.color,
          child: Column(
            children: [
              InkWell(
                onTap: () => setState(() => expanded = !expanded),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.book_rounded),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          sub.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: const Icon(Icons.expand_more),
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded)
  Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    color: Theme.of(context).colorScheme.surfaceVariant,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- MATERIALS ----
        const _SectionHeader(
          title: "Study Materials",
          icon: Icons.file_copy_rounded,
        ),
        const SizedBox(height: 12),

        if (sub.materials.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              "No materials available",
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.6),
              ),
            ),
          ),

        ...sub.materials.map(
          (m) => _FileRow(
            file: m,
            formatDate: widget.formatDate,
            getFileIcon: widget.getFileIcon,
            openUrl: widget.openUrl,
          ),
        ),

        const SizedBox(height: 18),

        // ---- QUESTION PAPERS ----
        const _SectionHeader(
          title: "Question Papers",
          icon: Icons.library_books_rounded,
        ),
        const SizedBox(height: 12),

        if (sub.questionPapers.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              "No question papers available",
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.6),
              ),
            ),
          ),

        ...sub.questionPapers.map(
          (p) => _FileRow(
            file: p,
            formatDate: widget.formatDate,
            getFileIcon: widget.getFileIcon,
            openUrl: widget.openUrl,
          ),
        ),
      ],
    ),
  )

            ],
          ),
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final ResourceFile file;
  final String Function(DateTime?) formatDate;
  final IconData Function(String) getFileIcon;
  final Future<void> Function(String) openUrl;

  const _FileRow({
    Key? key,
    required this.file,
    required this.formatDate,
    required this.getFileIcon,
    required this.openUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(getFileIcon(file.type)),
      title: Text(file.name),
      subtitle:
          file.date != null ? Text(formatDate(file.date)) : null,
      trailing: IconButton(
        icon: const Icon(Icons.download_rounded),
        onPressed: () => openUrl(file.url),
      ),
    );
  }
}
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({
    required this.title,
    required this.icon,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
