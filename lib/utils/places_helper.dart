import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';

class PlaceSearchResult {
  final String placeId;
  final String description;
  PlaceSearchResult(this.placeId, this.description);
}

class GooglePlacesSearchDelegate extends SearchDelegate<PlaceSearchResult?> {
  final String apiKey = "AIzaSyBB0IjpinF6s2Pe703LumC_EIT5pxV7LPU";

  @override
  String get searchFieldLabel => '搜尋地點 (支援中文)';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear, color: AppColors.textPrimary),
        onPressed: () {
          query = '';
        },
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList();
  }

  Widget _buildList() {
    if (query.isEmpty) return const SizedBox();

    return FutureBuilder<List<PlaceSearchResult>>(
      future: _search(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('搜尋失敗: ${snapshot.error}', style: const TextStyle(color: AppColors.textPrimary)));
        }
        final results = snapshot.data ?? [];
        if (results.isEmpty) {
          return const Center(child: Text('找不到相關地點', style: TextStyle(color: AppColors.textPrimary)));
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final place = results[index];
            return ListTile(
              leading: const Icon(Icons.location_on, color: AppColors.primary),
              title: Text(place.description, style: const TextStyle(color: AppColors.textPrimary)),
              onTap: () {
                close(context, place);
              },
            );
          },
        );
      },
    );
  }

  Future<List<PlaceSearchResult>> _search(String input) async {
    final uri = Uri.parse('https://places.googleapis.com/v1/places:autocomplete');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': apiKey,
      },
      body: jsonEncode({
        'input': input,
        'languageCode': 'zh-TW',
      }),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final suggestions = json['suggestions'] as List?;
      if (suggestions == null) return [];
      
      return suggestions.map((s) {
        final prediction = s['placePrediction'];
        return PlaceSearchResult(
            prediction['placeId'] ?? '',
            prediction['text']['text'] ?? '',
        );
      }).toList();
    } else {
      debugPrint("Places Search Error: ${response.body}");
    }
    return [];
  }
}
