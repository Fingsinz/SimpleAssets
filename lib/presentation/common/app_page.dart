import 'package:flutter/material.dart';

/// 页面壳体：新版界面直接使用纯色纸面与不透明圆角卡片。
class AppPage extends StatelessWidget {
  final Widget child;

  const AppPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) => child;
}

/// 与 [AppPage] 相同的纸面规则，但接收 sliver，供长列表虚拟化使用。
class AppPageSliver extends StatelessWidget {
  final Widget sliver;

  const AppPageSliver({super.key, required this.sliver});

  @override
  Widget build(BuildContext context) => sliver;
}
