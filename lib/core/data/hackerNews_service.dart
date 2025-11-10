import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HackerNewsService {
static Future<Map<String, dynamic>?> fetchDailyTopic() async {
  try {
    final response = await http.get(
      Uri.parse('https://hacker-news.firebaseio.com/v0/topstories.json'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch top stories');
    }

    final List<dynamic> storyIds = jsonDecode(response.body);

    final random = Random();
    final randomStoryId =
        storyIds[random.nextInt(min(10, storyIds.length))]; // pick from top 10

    final storyResponse = await http.get(
      Uri.parse('https://hacker-news.firebaseio.com/v0/item/$randomStoryId.json'),
    );

    if (storyResponse.statusCode != 200) {
      throw Exception('Failed to fetch story');
    }

    final Map<String, dynamic> story = jsonDecode(storyResponse.body);

    return {
      'title': story['title'],
      'description': story['text'] ??
          'Discover the latest in technology and innovation. Click below to read more about this trending topic.',
      'links': [
        {
          'name': 'Read Full Article',
          'url': story['url'] ??
              'https://news.ycombinator.com/item?id=${story['id']}'
        },
        {
          'name': 'HackerNews Discussion',
          'url': 'https://news.ycombinator.com/item?id=${story['id']}'
        }
      ],
    };
  } catch (err) {
    Text('Error: $err');
    return null;
  }
}
}