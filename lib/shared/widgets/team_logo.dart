import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class TeamLogo extends StatelessWidget {
  const TeamLogo({
    super.key,
    this.logoUrl,
    required this.teamName,
    this.size = 44,
  });

  final String? logoUrl;
  final String teamName;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (logoUrl != null && logoUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: logoUrl!,
        width: size,
        height: size,
        placeholder: (BuildContext context, String url) => _placeholder(),
        errorWidget: (BuildContext context, String url, Object error) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceAlt,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          teamName.isNotEmpty ? teamName[0] : '?',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
