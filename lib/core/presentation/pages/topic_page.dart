import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/hackerNews_service.dart';

class TopicPage extends StatefulWidget {
  const TopicPage({super.key});

  @override
  State<TopicPage> createState() => _TopicPageState();
}

class _TopicPageState extends State<TopicPage> {

  Map<String, dynamic>? dailyTopic;

  @override
  void initState() {
    super.initState();
    loadDailyTopic();
  }

  Future<void> loadDailyTopic() async {
    final topic = await HackerNewsService.fetchDailyTopic();

    if (topic != null) {
      setState(() {
        dailyTopic = topic;
      });
    }
  }

  
  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;

    var screenHeight = screenSize.height;
    var screenWidth = screenSize.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(title: Text("Vidivu"), backgroundColor: Colors.transparent, elevation: 0,),
        body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("TOPIC OF THE DAY",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.inversePrimary)),
          ),
          (dailyTopic == null)
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        dailyTopic!['title'],
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).colorScheme.inversePrimary),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                          left: 8.0, right: 6.0, bottom: 12.0),
                      child: Text(
                        softWrap: true,
                        dailyTopic!['description'],
                        style: TextStyle(
                            fontSize: 20,
                            color:
                                Theme.of(context).colorScheme.inversePrimary),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () async {
                      final Uri url = Uri.parse(dailyTopic!['links'][0]['url']);
                                    
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Couldn't Open URL.")));
                      }
                    },
                        child: Text("Read More", style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color:
                                    Theme.of(context).colorScheme.inversePrimary),),
                      ),
                    )
                  ],
                ),
        ],
      ),),
    );
  }
}