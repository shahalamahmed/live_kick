import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/highlight.dart';
import '../../../shared/widgets/api_error_widget.dart';
import '../providers/highlights_providers.dart';

class HighlightsScreen extends ConsumerStatefulWidget {
  const HighlightsScreen({super.key});

  @override
  ConsumerState<HighlightsScreen> createState() => _HighlightsScreenState();
}

class _HighlightsScreenState extends ConsumerState<HighlightsScreen> {
  String? _playingId;
  WebViewController? _webController;

  void _play(Highlight highlight) {
    final WebViewController controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..loadRequest(Uri.parse(highlight.youtubeEmbedUrl));
    setState(() {
      _playingId = highlight.youtubeId;
      _webController = controller;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Highlight>> highlightsAsync = ref.watch(highlightsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Highlights')),
      body: highlightsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
        error: (Object error, StackTrace stackTrace) => ApiErrorWidget(
          message: 'Could not load highlights',
          onRetry: () => ref.invalidate(highlightsProvider),
        ),
        data: (List<Highlight> highlights) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: <Widget>[
              if (_playingId != null && _webController != null) ...<Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: WebViewWidget(controller: _webController!),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              ...highlights.map(
                (Highlight highlight) => _HighlightCard(
                  highlight: highlight,
                  isPlaying: _playingId == highlight.youtubeId,
                  onTap: () => _play(highlight),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.highlight,
    required this.isPlaying,
    required this.onTap,
  });

  final Highlight highlight;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPlaying ? AppTheme.primary : AppTheme.border,
            width: 0.5,
          ),
        ),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              child: Stack(
                children: <Widget>[
                  CachedNetworkImage(
                    imageUrl: highlight.youtubeThumbnail,
                    width: 110,
                    height: 68,
                    fit: BoxFit.cover,
                    placeholder: (BuildContext context, String url) => Container(
                      width: 110,
                      height: 68,
                      color: AppTheme.surfaceAlt,
                      child: const Icon(Icons.sports_soccer_rounded, color: AppTheme.textSecondary),
                    ),
                    errorWidget: (BuildContext context, String url, Object error) => Container(
                      width: 110,
                      height: 68,
                      color: AppTheme.surfaceAlt,
                      child: const Icon(Icons.broken_image_rounded, color: AppTheme.textSecondary),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        highlight.duration,
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      highlight.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${highlight.league} | ${highlight.views} views',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                isPlaying ? Icons.pause_circle_rounded : Icons.play_circle_rounded,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
