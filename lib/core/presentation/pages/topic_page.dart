import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class TopicPage extends StatefulWidget {
  final Map<String, dynamic>? dailyTopic;

  const TopicPage({super.key, required this.dailyTopic});

  @override
  State<TopicPage> createState() => _TopicPageState();
}

class _TopicPageState extends State<TopicPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    Future.delayed(Duration(milliseconds: 150), () {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(
            color: theme.colorScheme.inversePrimary,
          ),
          title: Text(
            "Vidivu",
            style: GoogleFonts.instrumentSerif(
              color: theme.colorScheme.inversePrimary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: theme.colorScheme.secondary.withOpacity(0.5),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ),

        body: widget.dailyTopic == null
            ? Center(child: CircularProgressIndicator())
            : FadeTransition(
                opacity: _fade,
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // --- SECTION TITLE ---
                        Text(
                          "TOPIC OF THE DAY",
                          style: GoogleFonts.instrumentSerif(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.inversePrimary,
                            shadows: [
                              Shadow(
                                  color: theme.colorScheme.secondary.withOpacity(0.5),
                                  blurRadius: 8)
                            ],
                          ),
                        ),

                        SizedBox(height: 24),

                        // --- CARD ---
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: theme.cardColor.withOpacity(0.65),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 15,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Text(
                                widget.dailyTopic!['title'],
                                style: TextStyle(
                                  fontSize: 22,
                                  color: theme.colorScheme.inversePrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 12),

                              // Description
                              Text(
                                widget.dailyTopic!['description'],
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 1.45,
                                  color: theme.colorScheme.inversePrimary.withOpacity(0.9),
                                ),
                              ),

                              SizedBox(height: 28),

                              // --- BUTTON ---
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    backgroundColor: theme.colorScheme.secondary,
                                  ),
                                onPressed: () async {
  try {
    final link = widget.dailyTopic!['links'][0]['url'];
    if (link == null || link.toString().isEmpty) {
      throw Exception("No article URL available");
    }

    Uri url = Uri.parse(link);

    // Ensure scheme exists
    if (!url.hasScheme) {
      url = Uri.parse("https://$link");
    }

    final canOpen = await canLaunchUrl(url);
    if (!canOpen) {
      throw Exception("Cannot open this link");
    }

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("This story has no external article.")),
    );
  }
},

                                  child: Text(
                                    "Read More",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSecondary,
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
