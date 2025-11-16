import 'package:flutter/material.dart';
import 'package:vidivu_app/features/components/resource_tile.dart';

class FirstSemesterPage extends StatefulWidget {
  const FirstSemesterPage({super.key});

  @override
  State<FirstSemesterPage> createState() => _FirstSemesterPageState();
}

class _FirstSemesterPageState extends State<FirstSemesterPage> {

  void countMaterials() {

  }

  void countPapers() {

  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ResourceTile(
            subject: "Data Structures",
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