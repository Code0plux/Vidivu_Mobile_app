import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/theme_cubit.dart';

class MaterialTile extends StatefulWidget {
  const MaterialTile({super.key});

  @override
  State<MaterialTile> createState() => _MaterialTileState();
}

class _MaterialTileState extends State<MaterialTile> {

  void downloadFile() {

  }
  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    bool isDarkMode = context.read<ThemeCubit>().isDarkMode;

    return Padding(
        padding: EdgeInsets.all(screenHeight * 0.018),
        child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                  color: Theme.of(context).colorScheme.inversePrimary),
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Row(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                      top: screenHeight * 0.010, bottom: screenHeight * 0.010,  left: screenWidth * 0.024),
                  child: Icon(Icons.note,
                      color: isDarkMode
                          ? Theme.of(context).colorScheme.inversePrimary
                          : Theme.of(context).colorScheme.inversePrimary),
                ),
                Padding(
                  padding: EdgeInsets.only(
                      top: screenHeight * 0.010, bottom: screenHeight * 0.010, left: screenWidth * 0.024),
                  child: Text("DSA NOTES",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDarkMode
                              ? Theme.of(context).colorScheme.secondary
                              : Theme.of(context).colorScheme.inversePrimary)),
                ),

                Spacer(),

                GestureDetector(
                  onTap: downloadFile,
                  child: Padding(
                    padding: EdgeInsets.only(top: screenHeight * 0.010, bottom: screenHeight * 0.010, right: screenWidth * 0.044),
                    child: Icon(
                      Icons.download,
                      color: isDarkMode
                          ? Theme.of(context).colorScheme.inversePrimary
                          : Theme.of(context).colorScheme.inversePrimary,
                    ),
                  ),
                )
              ],
            )));
  }
}
