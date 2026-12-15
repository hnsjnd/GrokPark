import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class FeedScreen extends StatefulWidget {
  final String category;
  const FeedScreen({super.key, required this.category});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final PageController _pageController = PageController();
  late final List<VideoItem> _items;

  @override
  void initState() {
    super.initState();
    // 示例数据，后续接入真实源
    _items = List.generate(10, (i) => VideoItem(
      id: '$i',
      title: '${widget.category} 视频 ${i + 1}',
      cover: 'https://picsum.photos/seed/${widget.category}$i/400/700',
      videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: _items.length,
      itemBuilder: (context, index) {
        return VideoCard(item: _items[index]);
      },
    );
  }
}

class VideoItem {
  final String id;
  final String title;
  final String cover;
  final String videoUrl;
  VideoItem({required this.id, required this.title, required this.cover, required this.videoUrl});
}

class VideoCard extends StatefulWidget {
  final VideoItem item;
  const VideoCard({super.key, required this.item});

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl))
      ..initialize().then((_) {
        if (mounted) setState(() => _initialized = true);
        _controller.setLooping(true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_initialized)
          VideoPlayer(_controller)
        else
          Image.network(widget.item.cover, fit: BoxFit.cover),
        Positioned(
          left: 16,
          bottom: 80,
          right: 80,
          child: Text(
            widget.item.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 8, color: Colors.black)],
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 100,
          child: Column(
            children: [
              _action(Icons.favorite_border, '1.2w'),
              const SizedBox(height: 20),
              _action(Icons.comment, '328'),
              const SizedBox(height: 20),
              _action(Icons.share, '分享'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _action(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
