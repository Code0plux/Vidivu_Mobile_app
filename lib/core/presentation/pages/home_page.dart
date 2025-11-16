// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vidivu_app/core/components/feature_tile_1.dart';
import 'package:vidivu_app/features/presentation/pages/resources_page.dart';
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
          iconTheme: IconThemeData(color: Theme.of(context).colorScheme.inversePrimary),
          title: Text("Vidivu",
              style: GoogleFonts.instrumentSerif(
                  fontSize: 24,
                  color: Theme.of(context).colorScheme.inversePrimary,
                  fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(overscroll: false),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                        top: screenHeight * 0.045, bottom: screenHeight * 0.015),
                    child: Text("Hello There, USER!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.inversePrimary,
                            fontSize: 24,
                            fontWeight: FontWeight.w500,
                            shadows: [Shadow(color: Theme.of(context).colorScheme.secondary.withOpacity(0.7), blurRadius: 10.0)])),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                        top: screenHeight * 0.025, bottom: screenHeight * 0.065, left: screenWidth * 0.015, right: screenHeight * 0.015),
                    child: Text("EVERYTHING. EVERYWHERE. ALL AT ONE PLACE.",
                        softWrap: true,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.instrumentSerif(
                            fontSize: 24,
                            color: Theme.of(context).colorScheme.inversePrimary,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: Theme.of(context).colorScheme.secondary.withOpacity(0.7), blurRadius: 10.0)])),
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
              
                  SizedBox(height: screenHeight * 0.065),
              

                  HomeFeatureTile(
                      title: "Academic Resources",
                      description: "Find every question paper and notes you'll ever need, here.",
                      imagePath: '',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ResourcesPage(feature: "Academic Resources")));
                      },
                  ),
                  HomeFeatureTile(
                      title: "Problem Solving",
                      description: "Dive deeper into problem-solving, with problems being updated everyday!",
                      imagePath: '',
                      onTap: () {
                        
                      },
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
