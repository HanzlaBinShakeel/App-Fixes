import 'package:shared_preferences/shared_preferences.dart';

/// Simple user profile data management
/// In a real app, this would be replaced with proper state management
class UserProfileData {
  static const String _keyName = 'user_name';
  static const String _keyBio = 'user_bio';
  static const String _keyLink = 'user_link';
  
  static const String _defaultName = 'Kris M';
  static const String _defaultBio = 'Describe yourself';
  static const String _defaultLink = 'instagram.com/User';
  
  /// Get user name
  static Future<String> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName) ?? _defaultName;
  }
  
  /// Set user name
  static Future<void> setName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name);
  }
  
  /// Get user bio
  static Future<String> getBio() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBio) ?? _defaultBio;
  }
  
  /// Set user bio
  static Future<void> setBio(String bio) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBio, bio);
  }
  
  /// Get user link
  static Future<String> getLink() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLink) ?? _defaultLink;
  }
  
  /// Set user link
  static Future<void> setLink(String link) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLink, link);
  }
  
  /// Get username (for display in app bar)
  static Future<String> getUsername() async {
    final name = await getName();
    // Convert name to username format (lowercase, no spaces)
    return name.toLowerCase().replaceAll(' ', '');
  }
}





