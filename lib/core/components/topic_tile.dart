import 'package:flutter/material.dart';

class TopicTile extends StatelessWidget {
  const TopicTile({super.key});

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return Container(
      height: screenHeight * 0.175,
      width: screenWidth * 0.95,
      decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.primary), borderRadius: BorderRadius.circular(24.0)),
    );
  }
}
