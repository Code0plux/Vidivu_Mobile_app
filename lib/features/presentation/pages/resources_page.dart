import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidivu_app/features/presentation/pages/first_semester_page.dart';
import 'package:vidivu_app/features/presentation/pages/second_semester_page.dart';
import 'package:vidivu_app/features/presentation/pages/third_semester_page.dart';

import '../../../theme/theme_cubit.dart';

class ResourcesPage extends StatefulWidget {
  final String feature;
  const ResourcesPage({super.key, required this.feature});

  @override
  State<ResourcesPage> createState() => _ResourcesPageState();
}

class _ResourcesPageState extends State<ResourcesPage> {

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.read<ThemeCubit>().isDarkMode;



    final List<Widget> pages = [
      FirstSemesterPage(),
      SecondSemesterPage(),
      ThirdSemesterPage(),
    ];

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.feature,
              style: TextStyle(
                  color: isDarkMode
                      ? Theme.of(context).colorScheme.inversePrimary
                      : Theme.of(context).colorScheme.inversePrimary)),
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(
              color: Theme.of(context).colorScheme.inversePrimary),
        ),
        body: pages[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            selectedItemColor: isDarkMode
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.inversePrimary,
            unselectedItemColor: isDarkMode
                    ? Theme.of(context).colorScheme.inversePrimary
                    : Theme.of(context).colorScheme.tertiary,
            items: [
              BottomNavigationBarItem(
                  icon: Icon(Icons.book,
                      color: Theme.of(context).colorScheme.inversePrimary),
                  label: "First Semester"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.book,
                      color: Theme.of(context).colorScheme.inversePrimary),
                  label: "Second Semester"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.book,
                      color: Theme.of(context).colorScheme.inversePrimary),
                  label: "Third Semester")
            ]),
      ),
    );
  }
}
