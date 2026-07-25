// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidivu_app/auth/data/token_service.dart';
import 'package:vidivu_app/constant/api_url.dart';
import 'package:vidivu_app/core/components/feature_tile_1.dart';
import 'package:vidivu_app/core/presentation/pages/senior_experience.dart';
import 'package:vidivu_app/core/presentation/pages/roll_number_input.dart';
import 'package:vidivu_app/core/data/user_service.dart';
import 'package:vidivu_app/features/presentation/pages/resources_page.dart';
import '/core/components/topic_tile.dart';
import '/components/drawer_widget.dart';
import 'attendance_tracker.dart';
import 'marking_system.dart';
import 'problem_solving_page.dart';
import 'project_guidance_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String userName = "";
  bool isLoadingName = true;
  String userRole = "";

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    try {
      final userData = await TokenService.getUserData();
      if (userData != null) {
        final firstName = userData['firstName'] ?? '';
        final lastName = userData['lastName'] ?? '';
        final role = userData['role'] ?? '';
        setState(() {
          userName = '$firstName $lastName'.trim();
          if (userName.isEmpty) userName = 'User';
          userRole = role;
          isLoadingName = false;
        });
      } else {
        setState(() {
          userName = "User";
          isLoadingName = false;
        });
      }
    } catch (e) {
      print('Error loading user name: $e');
      setState(() {
        userName = "User";
        isLoadingName = false;
      });
    }
  }

  

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Scaffold(
      endDrawer: const DrawerWidget(isSeniorPage: false),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        iconTheme:
            IconThemeData(color: Theme.of(context).colorScheme.inversePrimary),
        title: Text(
          "Vidivu",
          style: GoogleFonts.instrumentSerif(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
            shadows: [
              Shadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                blurRadius: 8,
              )
            ],
          ),
        ),
      ),

      body: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // --- HEADER ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text("👋", style: TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      isLoadingName 
                        ? SizedBox(
                            width: 100,
                            height: 26,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          )
                        : Text(
                            "Hello, $userName!",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.inversePrimary,
                            ),
                          ),
                      const SizedBox(height: 4),
                      Text(
                        "Everything. Everywhere.\nAll in one place.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 25),

              // --- TOPIC TILE ---
              TopicTile(),

              const SizedBox(height: 35),

              // --- FEATURE SECTION TITLE ---
              Row(
                children: [
                  Icon(Icons.star_rounded, color: Theme.of(context).colorScheme.inversePrimary),
                  const SizedBox(width: 6),
                  Text(
                    "Explore Features",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.inversePrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),

              const SizedBox(height: 18),

              // --- FEATURE TILES ---
              _FeatureCard(
                key: const ValueKey("academic_resources"),
                title: "Academic Resources",
                subtitle: "Notes, question papers & materials—fully organized.",
                icon: Icons.menu_book_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ResourcesPage(feature: "Academic Resources"),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              _FeatureCard(
                key: const ValueKey("senior_experiences"),
                title: "Senior Experiences",
                subtitle: "Learn from seniors' placement journeys & strategies.",
                icon: Icons.school_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SeniorExperiencesPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              _FeatureCard(
                key: const ValueKey("attendance_tracker"),
                title: "Attendance Tracker",
                subtitle: "Track and manage your class attendance records.",
                icon: Icons.checklist,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LeaveTrackerPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              if (userRole != 'senior')
                _FeatureCard(
                  key: const ValueKey("cgpa_calculator"),
                  title: "CGPA Calculator",
                  subtitle: "Calculate and track your semester grades and CGPA.",
                  icon: Icons.calculate,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MarkingSystemPage(),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 18),

              _FeatureCard(
                key: const ValueKey("problem_solving"),
                title: "Problem Solving",
                subtitle: "Practice coding problems by difficulty and category.",
                icon: Icons.code,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProblemSolvingPage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              _FeatureCard(
                key: const ValueKey("project_guidance"),
                title: "Project Guidance",
                subtitle: "Explore senior projects with GitHub and live demos.",
                icon: Icons.folder_special,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProjectGuidancePage(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _FeatureCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: Icon(widget.icon, size: 28, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Theme.of(context).colorScheme.inversePrimary,
                          )),
                      const SizedBox(height: 6),
                      Text(
                        widget.subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 18, color: Colors.black45)
              ],
            ),
          ),
        ),
      ),
    );
  }
}