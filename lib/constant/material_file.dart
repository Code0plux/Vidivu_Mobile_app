class MaterialFile {
  final String name;
  final String type;
  final String url;
  final String date;

  MaterialFile({
    required this.name,
    required this.type,
    required this.url,
    required this.date,
  });

  factory MaterialFile.fromJson(Map<String, dynamic> json) {
    return MaterialFile(
      name: json['name'],
      type: json['type'],
      url: json['url'],
      date: json['date'],
    );
  }
}
