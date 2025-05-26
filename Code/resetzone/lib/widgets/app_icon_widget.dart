import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AppIconWidget extends StatelessWidget {
  final String appIdentifier;
  final double size;

  const AppIconWidget({
    super.key,
    required this.appIdentifier,
    this.size = 40.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.2),
        color: _getBackgroundColor(appIdentifier),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: FaIcon(
          _getBrandIcon(appIdentifier),
          color: _getIconColor(appIdentifier),
          size: size * 0.6,
        ),
      ),
    );
  }

  // Get the real brand icon from Font Awesome
  IconData _getBrandIcon(String identifier) {
    switch (identifier.toLowerCase()) {
      case 'instagram':
        return FontAwesomeIcons.instagram;
      case 'facebook':
        return FontAwesomeIcons.facebookF;
      case 'tiktok':
        return FontAwesomeIcons.tiktok;
      case 'twitter':
      case 'x':
        return FontAwesomeIcons.xTwitter;
      case 'whatsapp':
        return FontAwesomeIcons.whatsapp;
      case 'youtube':
        return FontAwesomeIcons.youtube;
      case 'snapchat':
        return FontAwesomeIcons.snapchat;
      case 'linkedin':
        return FontAwesomeIcons.linkedinIn;
      case 'discord':
        return FontAwesomeIcons.discord;
      case 'reddit':
        return FontAwesomeIcons.reddit;
      case 'telegram':
        return FontAwesomeIcons.telegram;
      case 'pinterest':
        return FontAwesomeIcons.pinterest;
      case 'twitch':
        return FontAwesomeIcons.twitch;
      case 'spotify':
        return FontAwesomeIcons.spotify;
      case 'netflix':
        return FontAwesomeIcons.tv; // Netflix doesn't have official FA icon
      case 'gmail':
        return FontAwesomeIcons.envelope;
      case 'chrome':
        return FontAwesomeIcons.chrome;
      case 'amazon':
        return FontAwesomeIcons.amazon;
      case 'uber':
        return FontAwesomeIcons.uber;
      case 'slack':
        return FontAwesomeIcons.slack;
      case 'zoom':
        return FontAwesomeIcons.video;
      case 'dropbox':
        return FontAwesomeIcons.dropbox;
      case 'maps':
        return FontAwesomeIcons.mapMarked;
      case 'steam':
        return FontAwesomeIcons.steam;
      default:
        return FontAwesomeIcons.mobileScreenButton;
    }
  }

  // Get the brand's official background color
  Color _getBackgroundColor(String identifier) {
    switch (identifier.toLowerCase()) {
      case 'instagram':
        return const Color(0xFFE4405F);
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'tiktok':
        return const Color(0xFF000000);
      case 'twitter':
      case 'x':
        return const Color(0xFF000000);
      case 'whatsapp':
        return const Color(0xFF25D366);
      case 'youtube':
        return const Color(0xFFFF0000);
      case 'snapchat':
        return const Color(0xFFFFFC00);
      case 'linkedin':
        return const Color(0xFF0A66C2);
      case 'discord':
        return const Color(0xFF5865F2);
      case 'reddit':
        return const Color(0xFFFF4500);
      case 'telegram':
        return const Color(0xFF0088CC);
      case 'pinterest':
        return const Color(0xFFBD081C);
      case 'twitch':
        return const Color(0xFF9146FF);
      case 'spotify':
        return const Color(0xFF1DB954);
      case 'netflix':
        return const Color(0xFFE50914);
      case 'gmail':
        return const Color(0xFFEA4335);
      case 'chrome':
        return const Color(0xFF4285F4);
      case 'amazon':
        return const Color(0xFFFF9900);
      case 'uber':
        return const Color(0xFF000000);
      case 'slack':
        return const Color(0xFF4A154B);
      case 'zoom':
        return const Color(0xFF2D8CFF);
      case 'dropbox':
        return const Color(0xFF0061FF);
      case 'maps':
        return const Color(0xFF34A853);
      case 'steam':
        return const Color(0xFF1B2838);
      default:
        return const Color(0xFF6366F1);
    }
  }

  // Get the appropriate icon color (usually white, but some need different colors)
  Color _getIconColor(String identifier) {
    switch (identifier.toLowerCase()) {
      case 'snapchat':
        return Colors.black; // Black icon on yellow background
      default:
        return Colors.white;
    }
  }


} 