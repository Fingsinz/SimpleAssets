import 'package:flutter/material.dart';

/// 页面 AppBar 标题：只保留页面名，不再带副标题与书脊线。
class PageTitle extends StatelessWidget {
  final String title;

  const PageTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
