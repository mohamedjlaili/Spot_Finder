import 'package:flutter/material.dart';

/// Simple global favourites store using ChangeNotifier.
/// All screens share the same instance via FavouritesService.instance.
class FavouritesService extends ChangeNotifier {
  FavouritesService._();
  static final FavouritesService instance = FavouritesService._();

  final List<Map<String, dynamic>> _favourites = [];

  List<Map<String, dynamic>> get favourites => List.unmodifiable(_favourites);

  bool isFavourite(String name) =>
      _favourites.any((s) => s['name'] == name);

  void toggle(Map<String, dynamic> space) {
    final exists = _favourites.any((s) => s['name'] == space['name']);
    if (exists) {
      _favourites.removeWhere((s) => s['name'] == space['name']);
    } else {
      _favourites.add(Map<String, dynamic>.from(space)..['favorite'] = true);
    }
    notifyListeners();
  }
}
