import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vidivu_app/features/components/material_tile.dart';

import '../../theme/theme_cubit.dart';

class ResourceTile extends StatelessWidget {
  final String subject;
  final String subjectCode;
  final int materials;
  final int papers;
  const ResourceTile(
      {super.key,
      required this.subject,
      required this.subjectCode,
      required this.materials,
      required this.papers});

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    bool isDarkMode = context.read<ThemeCubit>().isDarkMode;
    return SingleChildScrollView(
      child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Container(
          decoration: BoxDecoration(
            border:
                Border.all(color: Theme.of(context).colorScheme.inversePrimary),
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              iconColor: Theme.of(context).colorScheme.inversePrimary,
              collapsedIconColor: Theme.of(context).colorScheme.inversePrimary,
              leading: Icon(
                Icons.book,
                size: 28,
                color: isDarkMode
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.inversePrimary,
              ),
              title: Text(subject,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.inversePrimary)),
              subtitle: Text(subjectCode,
                              style: TextStyle(
                                  color: isDarkMode
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .inversePrimary)),
              
              children: [
                Center(
                  child: Text("$materials Materials",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context)
                                            .colorScheme
                                            .inversePrimary)),
                ),
                Center(
                  child: Text("$papers Papers",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context)
                                            .colorScheme
                                            .inversePrimary)),
                ),
      
                  Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.015, left: screenWidth * 0.044),
                    child: Text("Study Materials",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context)
                                            .colorScheme
                                            .inversePrimary)),
                  ),     
      
                  MaterialTile(),
      
                  Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.015, left: screenWidth * 0.044),
                    child: Text("Question Papers",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDarkMode
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context)
                                            .colorScheme
                                            .inversePrimary)),
                  ),     
      
                  MaterialTile(),                   
                        
              ],
            ),
          ))),
    );
  }
}



/* Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  Icons.book,
                  size: 28,
                  color: isDarkMode
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.inversePrimary,
                ),
                Padding(
                  padding: EdgeInsets.only(left: screenWidth * 0.024),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Theme.of(context).colorScheme.secondary
                                  : Theme.of(context)
                                      .colorScheme
                                      .inversePrimary)),
                      Text(subjectCode,
                          style: TextStyle(
                              color: isDarkMode
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .inversePrimary))
                    ],
                  ),
                ),
                Spacer(),
                Padding(
                  padding: EdgeInsets.only(right: screenWidth * 0.024),
                  child: Column(
                    children: [
                      Text("$materials Materials",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Theme.of(context).colorScheme.secondary
                                  : Theme.of(context)
                                      .colorScheme
                                      .inversePrimary)),
                      Text("$papers Papers",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isDarkMode
                                  ? Theme.of(context).colorScheme.secondary
                                  : Theme.of(context)
                                      .colorScheme
                                      .inversePrimary)),
                    ],
                  ),
                )
              ],
            ),
            ElevatedButton(
                onPressed: () {},
                child: Icon(Icons.arrow_forward,
                    color: Theme.of(context).colorScheme.secondary))
          ],
        ),
      ),*/
