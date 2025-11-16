import 'package:flutter/material.dart';

import '../../components/resource_tile.dart';

class SecondSemesterPage extends StatefulWidget {
  const SecondSemesterPage({super.key});

  @override
  State<SecondSemesterPage> createState() => _SecondSemesterPageState();
}

class _SecondSemesterPageState extends State<SecondSemesterPage> {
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