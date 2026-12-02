
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myanime_1/auth_service.dart';

class FavoritesController extends ChangeNotifier {
  Set<String> _favoriteIds = {};

  String? _loadedUsername;
  bool _isLoaded = false;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  bool isFavorite(String animeId) {
    return _favoriteIds.contains(animeId);
  }

  Future<void> loadForCurrentUser() async {
    final username = authController.currentUser;

    if (_isLoaded && _loadedUsername == username) {
      return;
    }

    _loadedUsername = username;
    _favoriteIds = {};

    if (username != null) {
      final prefs = await SharedPreferences.getInstance();

      final savedIds =
          prefs.getStringList('favorites_$username') ?? [];

      _favoriteIds = savedIds.toSet();
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleFavorite(String animeId) async {
    final username = authController.currentUser;

    if (username == null) return;

    if (!_isLoaded || _loadedUsername != username) {
      await loadForCurrentUser();
    }

    if (_favoriteIds.contains(animeId)) {
      _favoriteIds.remove(animeId);
    } else {
      _favoriteIds.add(animeId);
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'favorites_$username',
      _favoriteIds.toList(),
    );
  }
}

final favoritesController = FavoritesController();
