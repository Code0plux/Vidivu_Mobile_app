import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:vidivu_app/core/data/hackerNews_service.dart';
import 'package:vidivu_app/core/presentation/pages/topic_page.dart';

class TopicTile extends StatefulWidget {
  const TopicTile({super.key});

  @override
  State<TopicTile> createState() => _TopicTileState();
}

class _TopicTileState extends State<TopicTile> {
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text("TOPIC OF THE DAY",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.inversePrimary)),
        ),
        Container(
          width: screenWidth * 0.95,
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.primary),
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: (dailyTopic == null)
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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).colorScheme.inversePrimary),
                      ),
                    ),
                    Center(
                      child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => TopicPage(dailyTopic: dailyTopic)));
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("MORE",
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .inversePrimary)),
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
      ],
    );
  }
}
