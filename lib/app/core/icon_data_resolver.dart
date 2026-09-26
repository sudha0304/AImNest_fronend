import 'package:flutter/material.dart';

const Map<int, IconData> _materialIconsByCodePoint = {
  0xf8b4: Icons.menu_book_rounded,
  0xf02c8: Icons.workspaces_rounded,
  0xf768: Icons.flag_rounded,
  0xf5a9: Icons.bar_chart_rounded,
  0xf635: Icons.check_circle_rounded,
  0xf64c: Icons.cloud_done_rounded,
  0xf03c0: Icons.workspace_premium_rounded,
  0xf019a: Icons.smart_toy_rounded,
  0xf707: Icons.emoji_events_rounded,
};

IconData materialIconFromCodePoint(int codePoint) =>
    _materialIconsByCodePoint[codePoint] ?? Icons.help_outline_rounded;
