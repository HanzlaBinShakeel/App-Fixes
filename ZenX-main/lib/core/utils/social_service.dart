import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

/// Service for handling social media interactions
class SocialService {
  // Social media URLs
  static const String instagramUrl = 'https://www.instagram.com/hevyapp';
  static const String youtubeUrl = 'https://www.youtube.com/@hevyapp';
  static const String tiktokUrl = 'https://www.tiktok.com/@hevyapp';
  static const String facebookUrl = 'https://www.facebook.com/hevyapp';
  static const String redditUrl = 'https://www.reddit.com/r/hevy';
  static const String twitterUrl = 'https://twitter.com/hevyapp';
  
  /// Share app message
  static const String shareMessage = 'Check out ZenX - A powerful fitness tracking app! 🏋️‍♂️';

  /// Open Instagram
  static Future<void> openInstagram() async {
    await _launchUrl(instagramUrl);
  }

  /// Open YouTube
  static Future<void> openYouTube() async {
    await _launchUrl(youtubeUrl);
  }

  /// Open TikTok
  static Future<void> openTikTok() async {
    await _launchUrl(tiktokUrl);
  }

  /// Open Facebook
  static Future<void> openFacebook() async {
    await _launchUrl(facebookUrl);
  }

  /// Open Reddit
  static Future<void> openReddit() async {
    await _launchUrl(redditUrl);
  }

  /// Open Twitter/X
  static Future<void> openTwitter() async {
    await _launchUrl(twitterUrl);
  }

  /// Share app via native share dialog
  static Future<void> shareApp() async {
    await Share.share(shareMessage);
  }

  /// Launch URL helper
  static Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      throw 'Could not launch $url';
    }
  }
}



