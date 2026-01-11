import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidivu_app/features/presentation/pages/resources_page.dart';
import 'package:vidivu_app/core/presentation/pages/attendance_tracker.dart';
import 'package:vidivu_app/core/presentation/pages/marking_system.dart';
import 'package:vidivu_app/auth/data/token_service.dart';
import '../theme/theme_cubit.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant/api_url.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  String userName = "";
  bool isLoadingName = true;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    try {
      final token = await TokenService.getToken();
      if (token == null) {
        setState(() {
          userName = "User";
          isLoadingName = false;
        });
        return;
      }

      // Use the same endpoint as marking system
      final response = await http.get(
        Uri.parse('${ApiUrl.baseUrl}/api/students/scores'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200 && mounted) {
        final data = json.decode(response.body);
        final studentData = data['data'];
        final name = studentData['name'] ?? 'User';
        
        setState(() {
          userName = name;
          isLoadingName = false;
        });
      } else {
        setState(() {
          userName = "User";
          isLoadingName = false;
        });
      }
    } catch (e) {
      print('Error loading user name in drawer: $e');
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

    // Cache colors to avoid recalculation
    final tileBg = theme.brightness == Brightness.dark ? Colors.white10 : Colors.black12;
    final iconColor = theme.colorScheme.inversePrimary.withOpacity(0.85);
    final textColor = theme.colorScheme.inversePrimary.withOpacity(0.9);

    return SafeArea(
      child: Drawer(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        child: Column(
          children: [
            // Header with reduced shadow complexity
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 34),
              decoration: BoxDecoration(
                color: tileBg,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  )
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

            // -------------------------------------------
            //                 MENU TILES
            // -------------------------------------------
            _menuTile(
              context: context,
              label: "Academic Resources",
              icon: Icons.book,
              tileBg: tileBg,
              iconColor: iconColor,
              textColor: textColor,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const ResourcesPage(feature: "Academic Resources"),
                  ),
                );
              },
            ),

            _menuTile(
              context: context,
              label: "Senior's Experience",
              icon: Icons.people_alt_outlined,
              tileBg: tileBg,
              iconColor: iconColor,
              textColor: textColor,
            ),

            _menuTile(
              context: context,
              label: "Attendance Tracker",
              icon: Icons.checklist,
              tileBg: tileBg,
              iconColor: iconColor,
              textColor: textColor,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LeaveTrackerPage(),
                  ),
                );
              },
            ),

            _menuTile(
              context: context,
              label: "CGPA Calculator",
              icon: Icons.calculate,
              tileBg: tileBg,
              iconColor: iconColor,
              textColor: textColor,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MarkingSystemPage(),
                  ),
                );
              },
            ),

            const Spacer(),

            // -------------------------------------------
            //               THEME SWITCH
            // -------------------------------------------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  "Dark Mode",
                  style: TextStyle(
                    fontSize: 15,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: CupertinoSwitch(
                  value: themeCubit.isDarkMode,
                  onChanged: (value) {
                    context.read<ThemeCubit>().toggleTheme();
                  },
                ),
              ),
            ),

            // -------------------------------------------
            //                  LOGOUT BUTTON
            // -------------------------------------------
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: ListTile(
                onTap: logout,
                leading: Icon(Icons.logout, color: Colors.redAccent),
                title: Text(
                  "Logout",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // -------------------------------------------
  //          REUSABLE MENU TILE
  // -------------------------------------------
  Widget _menuTile({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color tileBg,
    required Color iconColor,
    required Color textColor,
    VoidCallback? onTap,
  }) {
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
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
