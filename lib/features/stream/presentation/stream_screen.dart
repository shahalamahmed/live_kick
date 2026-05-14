import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/match.dart';
import '../../../domain/entities/match_status.dart';
import '../../../domain/entities/stream_link.dart';
import '../../../domain/entities/stream_type.dart';
import '../../../shared/widgets/widgets.dart';
import '../providers/stream_providers.dart';

class StreamScreen extends ConsumerStatefulWidget {
  const StreamScreen({super.key, required this.match});

  final Match match;

  @override
  ConsumerState<StreamScreen> createState() => _StreamScreenState();
}

class _StreamScreenState extends ConsumerState<StreamScreen> {
  VideoPlayerController? _videoPlayerController;
  WebViewController? _webViewController;

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    super.dispose();
  }

  Future<void> _loadStream(StreamLink stream) async {
    ref.read(streamPlaybackErrorProvider(widget.match.id).notifier).state = null;
    try {
      if (stream.type == StreamType.m3u8) {
        await _videoPlayerController?.dispose();
        _webViewController = null;
        final VideoPlayerController controller = VideoPlayerController.networkUrl(
          Uri.parse(stream.url),
          httpHeaders: <String, String>{
            if (stream.referer case final String value) 'Referer': value,
            if (stream.userAgent case final String value) 'User-Agent': value,
          },
        );
        await controller.initialize();
        await controller.setLooping(false);
        await controller.play();
        _videoPlayerController = controller;
      } else {
        await _videoPlayerController?.dispose();
        _videoPlayerController = null;
        _webViewController = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setBackgroundColor(Colors.black)
          ..loadRequest(Uri.parse(stream.url));
      }
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      await _videoPlayerController?.dispose();
      _videoPlayerController = null;
      _webViewController = null;
      ref.read(streamPlaybackErrorProvider(widget.match.id).notifier).state = 'This stream could not be loaded.';
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<StreamLink>> streamAsync = ref.watch(streamLinksProvider(widget.match.id));
    final int activeIndex = ref.watch(activeStreamIndexProvider(widget.match.id));
    final String? playbackError = ref.watch(streamPlaybackErrorProvider(widget.match.id));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: <Widget>[
          _buildPlayerArea(playbackError),
          _buildMatchInfo(),
          Expanded(
            child: streamAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primary)),
              error: (Object error, StackTrace stackTrace) => const Center(
                child: Text('Could not load streams', style: TextStyle(color: AppTheme.textSecondary)),
              ),
              data: (List<StreamLink> streams) {
                if (_videoPlayerController == null && _webViewController == null && playbackError == null && streams.isNotEmpty) {
                  WidgetsBinding.instance.addPostFrameCallback((Duration timeStamp) {
                    if (!mounted) {
                      return;
                    }
                    _loadStream(streams[activeIndex]);
                  });
                }
                return _StreamSelector(
                  streams: streams,
                  activeIndex: activeIndex,
                  onSelect: (int index) {
                    ref.read(activeStreamIndexProvider(widget.match.id).notifier).state = index;
                    _loadStream(streams[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerArea(String? playbackError) {
    return Stack(
      children: <Widget>[
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ColoredBox(
            color: Colors.black,
            child: _buildPlayer(playbackError),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black45),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayer(String? playbackError) {
    if (_videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: _videoPlayerController!.value.size.width,
          height: _videoPlayerController!.value.size.height,
          child: VideoPlayer(_videoPlayerController!),
        ),
      );
    }
    if (_webViewController != null) {
      return WebViewWidget(controller: _webViewController!);
    }
    if (playbackError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            playbackError,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }
    return const Center(
      child: CircularProgressIndicator(color: AppTheme.primary),
    );
  }

  Widget _buildMatchInfo() {
    final Match match = widget.match;
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          TeamLogo(logoUrl: match.homeLogo, teamName: match.homeTeam, size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${match.homeTeam}  ${match.scoreDisplay}  ${match.awayTeam}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          TeamLogo(logoUrl: match.awayLogo, teamName: match.awayTeam, size: 32),
          const SizedBox(width: 12),
          if (match.status == MatchStatus.live)
            LiveBadge(minute: match.minute)
          else
            Text(
              match.status == MatchStatus.finished ? 'FT' : match.scoreDisplay,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

class _StreamSelector extends StatelessWidget {
  const _StreamSelector({
    required this.streams,
    required this.activeIndex,
    required this.onSelect,
  });

  final List<StreamLink> streams;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    if (streams.isEmpty) {
      return const Center(
        child: Text('No streams available', style: TextStyle(color: AppTheme.textSecondary)),
      );
    }

    return ColoredBox(
      color: AppTheme.background,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        itemCount: streams.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final StreamLink stream = streams[index];
          final bool isActive = index == activeIndex;
          return GestureDetector(
            onTap: () => onSelect(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primary.withValues(alpha: 0.15) : AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive ? AppTheme.primary : AppTheme.border,
                  width: isActive ? 1.5 : 0.5,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    stream.type == StreamType.m3u8 ? Icons.videocam_rounded : Icons.web_rounded,
                    color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      stream.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isActive ? AppTheme.primary : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  _Badge(
                    label: stream.quality,
                    background: stream.isHighDefinition ? Colors.blue.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.2),
                    foreground: stream.isHighDefinition ? Colors.blue[300]! : AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  _Badge(
                    label: stream.type == StreamType.m3u8 ? 'M3U8' : 'Embed',
                    background: stream.type == StreamType.m3u8
                        ? Colors.green.withValues(alpha: 0.15)
                        : Colors.orange.withValues(alpha: 0.15),
                    foreground: stream.type == StreamType.m3u8 ? Colors.green[300]! : Colors.orange[300]!,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}
