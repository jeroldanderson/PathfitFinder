import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the IDs of saved (hearted) listings on this phone, one list per
/// account, so Saved survives closing the app. Only IDs are stored; the
/// listing cards are fetched again from the server when the app opens.
class SavedListingsStore {
  const SavedListingsStore();

  static String _key(String account) => 'saved_listing_ids.$account';

  Future<List<String>> load(String account) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key(account)) ?? const [];
  }

  Future<void> save(String account, List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(account), ids);
  }
}
