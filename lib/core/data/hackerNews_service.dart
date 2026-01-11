import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HackerNewsService {
  static Future<Map<String, dynamic>?> fetchDailyTopic() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().split('T')[0];
      final lastFetchDate = prefs.getString('last_topic_date');
      final cachedTopic = prefs.getString('cached_topic');

      // Return cached topic if it's from today
      if (lastFetchDate == today && cachedTopic != null) {
        return jsonDecode(cachedTopic);
      }

      final response = await http.get(
        Uri.parse('https://hacker-news.firebaseio.com/v0/topstories.json'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch top stories');
      }

      final List<dynamic> storyIds = jsonDecode(response.body);

      final random = Random();
      final randomStoryId =
          storyIds[random.nextInt(min(10, storyIds.length))];

      final storyResponse = await http.get(
        Uri.parse('https://hacker-news.firebaseio.com/v0/item/$randomStoryId.json'),
      );

      if (storyResponse.statusCode != 200) {
        throw Exception('Failed to fetch story');
      }

      final Map<String, dynamic> story = jsonDecode(storyResponse.body);

     final topicData = {
  'title': story['title'],
  'description': story['text'] ??
      'Discover the latest in technology and innovation. Click below to read more about this trending topic.',
  'links': [
    {
      'name': 'Read Full Article',
      'url': story['url'], // may be null
    },
    {
      'name': 'HackerNews Discussion',
      'url': 'https://news.ycombinator.com/item?id=${story['id']}'
    }
  ],
};

      // Cache the topic with today's date
      await prefs.setString('last_topic_date', today);
      await prefs.setString('cached_topic', jsonEncode(topicData));

      return topicData;
    } catch (err) {
      Text('Error: $err');
      return null;
    }
  }
}