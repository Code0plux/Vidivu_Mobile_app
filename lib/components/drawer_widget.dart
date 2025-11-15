import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidivu_app/core/components/feature_tile.dart';

import '../theme/theme_cubit.dart';

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({super.key});

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  ThemeCubit theme = ThemeCubit();
  void logout() {}

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();

    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return SafeArea(
      child: Drawer(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                  top: screenHeight * 0.045, bottom: screenHeight * 0.025),
              child: Icon(Icons.person,
                  color: Theme.of(context).colorScheme.inversePrimary,
                  size: 42.0),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.045),
              child: Text(
                "USER NAME",
                style: TextStyle(
                    color: Theme.of(context).colorScheme.inversePrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),
            FeatureTile(
                feature: "ACADEMIC RESOURCES",
                icon: Icon(
                  Icons.book,
                  color: Theme.of(context).colorScheme.inversePrimary,
                )),
            FeatureTile(
                feature: "PROBLEM SOLVING",
                icon: Icon(Icons.computer,
                    color: Theme.of(context).colorScheme.inversePrimary)),
            FeatureTile(
                feature: "PROJECT GUIDELINES",
                icon: Icon(Icons.work,
                    color: Theme.of(context).colorScheme.inversePrimary)),
            FeatureTile(
                feature: "SENIOR'S EXPERIENCE",
                icon: Icon(Icons.accessibility_new,
                    color: Theme.of(context).colorScheme.inversePrimary)),
            Spacer(),
            Row(
              children: [
                Text(
                  "Dark Mode",
                  style: TextStyle(
                      color: themeCubit.isDarkMode
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.inversePrimary),
                ),
                CupertinoSwitch(
                    value: context.watch<ThemeCubit>().isDarkMode,
                    onChanged: (bool value) {
                      context.read<ThemeCubit>().toggleTheme();
                    }),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.024),
              child: GestureDetector(
                  onTap: logout,
                  child: ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: Colors.redAccent,
                    ),
                    title: Text(
                      "LOGOUT",
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold),
                    ),
                  )),
            )
          ],
        ),
      ),
    );
  }
}
