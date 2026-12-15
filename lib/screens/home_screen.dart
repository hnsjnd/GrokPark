import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('GrokPark'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await AuthService.instance.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Color(0xFFFF2D55),
            tabs: [
              Tab(text: '推荐'),
              Tab(text: 'JAV'),
              Tab(text: '本子'),
              Tab(text: '短视频'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            FeedScreen(category: '推荐'),
            FeedScreen(category: 'JAV'),
            FeedScreen(category: '本子'),
            FeedScreen(category: '短视频'),
          ],
        ),
      ),
    );
  }
}
