import 'package:flutter/material.dart';
import '/core/components/topic_tile.dart';
import '/components/drawer_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {

    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return Scaffold(
        endDrawer: DrawerWidget(),
        appBar: AppBar(
          title: Text("Vidivu",
              style: TextStyle(
                  color: Theme.of(context).colorScheme.inversePrimary,
                  fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.045, bottom: screenHeight * 0.015),
                child: Text("HELLO THERE, USER!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.inversePrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ),

              Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.025, bottom: screenHeight * 0.065),
                child: Text("EVERYTHING. EVERYWHERE. ALL AT ONE PLACE.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.inversePrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ),

              /*Padding(
                padding: EdgeInsets.only(top: screenHeight * 0.014, bottom: screenHeight * 0.015, left: screenWidth * 0.024, right: screenWidth * 0.024),
                child: Text("With Vidivu, searching for resources have become easier than ever. Gain Access to class notes and question papers for every subject, with one click!",
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.inversePrimary,
                        fontSize: 18,)),
              ) --ADD TO AUTH PAGE LATER-- */

              TopicTile(),
            ],
          ),
        ));
  }
}
