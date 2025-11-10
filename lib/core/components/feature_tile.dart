import 'package:flutter/material.dart';

class FeatureTile extends StatelessWidget {
  final String feature;
  final Icon icon;
  const FeatureTile({super.key, required this.feature, required this.icon});

  @override
  Widget build(BuildContext context) {

    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return Padding(
      padding: EdgeInsets.only(bottom: screenHeight * 0.005),
      child: ListTile(
        leading:
            icon,
        title: Text(
          feature,
          style: TextStyle(
            color: Theme.of(context).colorScheme.inversePrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
