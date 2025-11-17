// semester_model.dart
class Semester {
  final int semId;
  final String name;
  final List<Subject> subjects;

  Semester({
    required this.semId,
    required this.name,
    required this.subjects,
  });

  factory Semester.fromJson(Map<String, dynamic> json) {
    return Semester(
      semId: json['semId'] ?? 0,
      name: json['name'] ?? '',
      subjects: (json['subjects'] as List? ?? [])
          .map((s) => Subject.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Subject {
  final int id;
  final String name;
  final String code;
  final List<ResourceFile> materials;
  final List<ResourceFile> questionPapers;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.materials,
    required this.questionPapers,
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      materials: (json['materials'] as List? ?? [])
          .map((m) => ResourceFile.fromJson(m as Map<String, dynamic>))
          .toList(),
      questionPapers: (json['questionPapers'] as List? ?? [])
          .map((p) => ResourceFile.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ResourceFile {
  final String name;
  final String type;
  final String url;
  final DateTime? date;
  final String? uploadedBy;
  final int? marks;

  ResourceFile({
    required this.name,
    required this.type,
    required this.url,
    this.date,
    this.uploadedBy,
    this.marks,
  });

  factory ResourceFile.fromJson(Map<String, dynamic> json) {
    DateTime? parsed;
    try {
      if (json['date'] != null) parsed = DateTime.parse(json['date']);
    } catch (_) {
      parsed = null;
    }

    return ResourceFile(
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      url: json['url'] ?? '',
      date: parsed,
      uploadedBy: json['uploadedBy'] ?? json['uploadedByName'] ?? null,
      marks: json['marks'] != null ? (json['marks'] as num).toInt() : null,
    );
  }
}
