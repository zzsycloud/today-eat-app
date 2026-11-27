import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储：收藏、抽签历史、抽签后自动进入详情的开关
/// 所有数据只保存在本机，不上传服务器
class LocalStore {
  static const String _favoritesKey = 'favorites';
  static const String _historyKey = 'draw_history';
  static const String _autoOpenKey = 'auto_open_detail';
  static const int _historyLimit = 50;

  static Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  /// 读取收藏列表（存的是 FoodItem.id）
  static Future<Set<String>> getFavorites() async {
    final SharedPreferences prefs = await _prefs();
    return (prefs.getStringList(_favoritesKey) ?? <String>[]).toSet();
  }

  static Future<bool> isFavorite(String id) async {
    final Set<String> favorites = await getFavorites();
    return favorites.contains(id);
  }

  /// 收藏 / 取消收藏，返回操作后的收藏状态
  static Future<bool> toggleFavorite(String id) async {
    final SharedPreferences prefs = await _prefs();
    final List<String> favorites =
        List<String>.from(prefs.getStringList(_favoritesKey) ?? <String>[]);

    final bool nowFavorite = !favorites.contains(id);
    if (nowFavorite) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }

    await prefs.setStringList(_favoritesKey, favorites);
    return nowFavorite;
  }

  /// 读取抽签历史（最新的在前，存的是条目名称）
  static Future<List<String>> getHistory() async {
    final SharedPreferences prefs = await _prefs();
    return prefs.getStringList(_historyKey) ?? <String>[];
  }

  /// 记录一次抽签结果，最多保留最近 50 条
  static Future<void> addHistory(String label) async {
    final SharedPreferences prefs = await _prefs();
    final List<String> history =
        List<String>.from(prefs.getStringList(_historyKey) ?? <String>[]);

    history.insert(0, label);
    if (history.length > _historyLimit) {
      history.removeRange(_historyLimit, history.length);
    }

    await prefs.setStringList(_historyKey, history);
  }

  static Future<bool> getAutoOpenDetail() async {
    final SharedPreferences prefs = await _prefs();
    return prefs.getBool(_autoOpenKey) ?? true;
  }

  static Future<void> setAutoOpenDetail(bool value) async {
    final SharedPreferences prefs = await _prefs();
    await prefs.setBool(_autoOpenKey, value);
  }

  /// 粗略估算本地数据占用（按字符数近似字节数）
  static Future<int> approxBytes() async {
    final SharedPreferences prefs = await _prefs();
    int bytes = 0;

    for (final String key in <String>[_favoritesKey, _historyKey]) {
      for (final String value in prefs.getStringList(key) ?? <String>[]) {
        bytes += value.length;
      }
    }

    return bytes;
  }

  /// 清除全部本地数据
  static Future<void> clearAll() async {
    final SharedPreferences prefs = await _prefs();
    await prefs.remove(_favoritesKey);
    await prefs.remove(_historyKey);
    await prefs.remove(_autoOpenKey);
  }
}
