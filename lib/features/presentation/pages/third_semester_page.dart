import 'package:flutter/material.dart';

import '../../components/resource_tile.dart';

class ThirdSemesterPage extends StatefulWidget {
  const ThirdSemesterPage({super.key});

  @override
  State<ThirdSemesterPage> createState() => _ThirdSemesterPageState();
}

class _ThirdSemesterPageState extends State<ThirdSemesterPage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ResourceTile(
            subject: "Artificial Intelligence",
            subjectCode: "CA3101",
            materials: 5,
            papers: 2,
          ),
      
          ResourceTile(
            subject: "Database Technologies",
            subjectCode: "CA3102",
            materials: 1,
            papers: 1,
          ),
      
          ResourceTile(
            subject: "Java Programming",
            subjectCode: "CA3103",
            materials: 0,
            papers: 5,
          )
        ],
      ),
    );
  }
}