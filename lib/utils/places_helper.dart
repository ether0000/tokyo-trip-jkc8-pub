import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/app_theme.dart';
import '../repositories/places_repository.dart';
export '../repositories/places_repository.dart' show PlaceSearchResult;

class GooglePlacesSearchDelegate extends SearchDelegate<PlaceSearchResult?> {
  final PlacesRepository repository;

  GooglePlacesSearchDelegate({required this.repository});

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
      ),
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
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    if (query.isEmpty) return const SizedBox();

    return FutureBuilder<List<PlaceSearchResult>>(
      future: repository.searchPlaces(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              '搜尋失敗: ${snapshot.error}',
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          );
        }
        final results = snapshot.data ?? [];
        if (results.isEmpty) {
          return const Center(
            child: Text(
              '找不到相關地點',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          );
        }

        return ListView.builder(
          itemCount: results.length,
          itemBuilder: (context, index) {
            final place = results[index];
            return ListTile(
              leading: const Icon(Icons.location_on, color: AppColors.primary),
              title: Text(
                place.description,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              onTap: () => close(context, place),
            );
          },
        );
      },
    );
  }
}
