// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../theme/theme_cubit.dart';

class HomeFeatureTile extends StatefulWidget {

  final String title;
  final String imagePath;
  final String description;
  final Function()? onTap;

  const HomeFeatureTile({super.key, required this.title, required this.imagePath, required this.description, required this.onTap});

  @override
  State<HomeFeatureTile> createState() => _HomeFeatureTileState();
}

class _HomeFeatureTileState extends State<HomeFeatureTile> {
  
  @override
  Widget build(BuildContext context) {

    final bool isDarkMode = context.read<ThemeCubit>().isDarkMode;

    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return Padding(
      padding: EdgeInsets.only(top: screenHeight * 0.015, bottom: screenHeight * 0.015),
      child: Container(
        height: screenHeight * 0.40,
        width: screenHeight * 0.45,
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: Theme.of(context).colorScheme.primary),
            borderRadius: BorderRadius.circular(screenWidth * 0.08),
            image: DecorationImage(
                image: AssetImage(widget.imagePath),
                fit: BoxFit.fill,
                opacity: 0.6,
                repeat: ImageRepeat.noRepeat),
                boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.inversePrimary.withOpacity(0.7),blurRadius: 8.0, offset: const Offset(0, 6))],
            ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 18.0),
              child: Text(widget.title,
                  style: TextStyle(
                      color: !isDarkMode ? Theme.of(context).colorScheme.inversePrimary :Theme.of(context).colorScheme.secondary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(color: Theme.of(context).colorScheme.secondary.withOpacity(0.7), blurRadius: 10.0)])),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 18.0, bottom: 18.0, right: 18.0),
              child: Text(
                  widget.description,
                  softWrap: true,
                  style: TextStyle(
                    color: !isDarkMode ? Theme.of(context).colorScheme.inversePrimary : Theme.of(context).colorScheme.secondary,
                    fontSize: 14,
                    shadows: [Shadow(color: Theme.of(context).colorScheme.secondary.withOpacity(0.7), blurRadius: 10.0)]
                  )),
            ),
            Center(
              child: ElevatedButton(
                  onPressed: widget.onTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("GO",
                          style: TextStyle(
                              fontSize: 16,
                              color: isDarkMode ? 
                                  Theme.of(context).colorScheme.secondary :
                                  Theme.of(context).colorScheme.inversePrimary)),
                      Icon(
                        Icons.arrow_forward,
                        color: Theme.of(context).colorScheme.secondary,
                      )
                    ],
                  )),
            )
          ],
        ),
      ),
    );
  }
}
