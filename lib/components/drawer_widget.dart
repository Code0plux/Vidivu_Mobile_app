import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidivu_app/features/presentation/pages/resources_page.dart';
import 'package:vidivu_app/core/presentation/pages/attendance_tracker.dart';
import 'package:vidivu_app/core/presentation/pages/marking_system.dart';
import 'package:vidivu_app/core/presentation/pages/problem_solving_page.dart';
import 'package:vidivu_app/core/presentation/pages/project_guidance_page.dart';
import 'package:vidivu_app/core/presentation/pages/senior_dashboard.dart';
import 'package:vidivu_app/core/presentation/pages/home_page.dart';
import 'package:vidivu_app/core/presentation/pages/senior_home_page.dart';
import 'package:vidivu_app/core/presentation/pages/upload_resource_page.dart';
import 'package:vidivu_app/core/presentation/pages/upload_problem_page.dart';
import 'package:vidivu_app/core/presentation/pages/upload_project_page.dart';
import 'package:vidivu_app/auth/data/token_service.dart';
import '../theme/theme_cubit.dart';

class DrawerWidget extends StatefulWidget {
  final bool isSeniorPage;
  
  const DrawerWidget({super.key, this.isSeniorPage = false});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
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
      setState(() {
        userName = "User";
        isLoadingName = false;
      });
    }
  }

  void logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await TokenService.clearToken();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeCubit = context.watch<ThemeCubit>();
    final tileBg = theme.brightness == Brightness.dark ? Colors.white10 : Colors.black12;
    final iconColor = theme.colorScheme.inversePrimary.withOpacity(0.85);
    final textColor = theme.colorScheme.inversePrimary.withOpacity(0.9);

    return SafeArea(
      child: Drawer(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 34),
              decoration: BoxDecoration(
                color: tileBg,
                boxShadow: const [
                  BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2))
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: iconColor.withOpacity(0.15),
                    child: Icon(Icons.person, size: 42, color: iconColor),
                  ),
                  const SizedBox(height: 12),
                  isLoadingName
                      ? Container(
                          width: 80,
                          height: 22,
                          decoration: BoxDecoration(
                            color: iconColor.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )
                      : Text(
                          userName,
                          style: GoogleFonts.instrumentSerif(
                            fontSize: 22,
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (widget.isSeniorPage) ...[
              _menuTile(context: context, label: "Share Your Experience", icon: Icons.school_rounded, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SeniorHomePage())); }),
              _menuTile(context: context, label: "Upload Resources", icon: Icons.menu_book_rounded, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const UploadResourcePage())); }),
              _menuTile(context: context, label: "Upload Problem", icon: Icons.code, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const UploadProblemPage())); }),
              _menuTile(context: context, label: "Upload Project", icon: Icons.folder_special, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const UploadProjectPage())); }),
            ] else ...[
              _menuTile(context: context, label: "Academic Resources", icon: Icons.book, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const ResourcesPage(feature: "Academic Resources"))); }),
              _menuTile(context: context, label: "Senior's Experience", icon: Icons.people_alt_outlined, tileBg: tileBg, iconColor: iconColor, textColor: textColor),
              _menuTile(context: context, label: "Attendance Tracker", icon: Icons.checklist, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => LeaveTrackerPage())); }),
              if (userRole != 'senior')
                _menuTile(context: context, label: "CGPA Calculator", icon: Icons.calculate, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => MarkingSystemPage())); }),
              _menuTile(context: context, label: "Problem Solving", icon: Icons.code, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const ProblemSolvingPage())); }),
              _menuTile(context: context, label: "Project Guidance", icon: Icons.folder_special, tileBg: tileBg, iconColor: iconColor, textColor: textColor, onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const ProjectGuidancePage())); }),
            ],
            const Spacer(),
            if (userRole == 'senior')
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Senior View", style: TextStyle(fontSize: 15, color: textColor, fontWeight: FontWeight.w600)),
                  trailing: CupertinoSwitch(
                    value: widget.isSeniorPage,
                    onChanged: (value) {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => value ? const SeniorDashboard() : const HomePage()));
                    },
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text("Dark Mode", style: TextStyle(fontSize: 15, color: textColor, fontWeight: FontWeight.w600)),
                trailing: CupertinoSwitch(value: themeCubit.isDarkMode, onChanged: (value) { context.read<ThemeCubit>().toggleTheme(); }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: ListTile(
                onTap: logout,
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text("Logout", style: TextStyle(fontSize: 16, color: Colors.redAccent, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _menuTile({required BuildContext context, required String label, required IconData icon, required Color tileBg, required Color iconColor, required Color textColor, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Material(
        color: tileBg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 14),
                Text(label, style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w600))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
