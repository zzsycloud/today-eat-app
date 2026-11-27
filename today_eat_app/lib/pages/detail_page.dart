import 'dart:math';

import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/food_item.dart';
import '../services/local_store.dart';

/// 详情页：头图、基本信息、简介、窗口信息、供应菜品、底部操作栏
/// 收藏状态从本地存储读取，点击后写回本地
class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item});

  final FoodItem item;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static final Random _random = Random();

  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
    final bool favorite = await LocalStore.isFavorite(widget.item.id);
    if (!mounted) return;
    setState(() => _favorite = favorite);
  }

  Future<void> _toggleFavorite() async {
    final bool favorite = await LocalStore.toggleFavorite(widget.item.id);
    if (!mounted) return;
    setState(() => _favorite = favorite);
  }

  /// 再抽一次：随机换一项并替换当前详情页，同时记录历史
  Future<void> _drawAgain() async {
    final List<FoodItem> pool = allItems;
    final FoodItem item = pool[_random.nextInt(pool.length)];
    await LocalStore.addHistory(item.name);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => DetailPage(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('食堂详情'),
        actions: <Widget>[
          IconButton(
            tooltip: _favorite ? '取消收藏' : '收藏',
            onPressed: _toggleFavorite,
            icon: Icon(
              _favorite ? Icons.favorite : Icons.favorite_border,
              color: _favorite ? colors.primary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            height: 200,
            child: Image.asset(widget.item.image, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(widget.item.name, style: text.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  widget.item.subtitle,
                  style: text.bodySmall!.copyWith(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.item.tag,
                  style: text.labelMedium!.copyWith(color: colors.onSurfaceVariant),
                ),
                _sectionDivider(colors),
                Text('简介', style: text.titleMedium),
                const SizedBox(height: 8),
                Text(
                  '校园食堂，共两层。一层为快餐与面食窗口，二层为麻辣烫与自选小炒，支持校园卡与扫码支付。',
                  style: text.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
                ),
                _sectionDivider(colors),
                Text('窗口信息', style: text.titleMedium),
                const SizedBox(height: 8),
                const _InfoRow(label: '1 号窗口 · 兰州面食', value: '6:30 – 21:00'),
                const _InfoRow(label: '2 号窗口 · 快餐盖饭', value: '10:30 – 20:00'),
                const _InfoRow(
                  label: '3 号窗口 · 麻辣烫',
                  value: '10:30 – 21:00',
                  showDivider: false,
                ),
                _sectionDivider(colors),
                Text('今日供应菜品', style: text.titleMedium),
                const SizedBox(height: 8),
                const _DishRow(
                  name: '兰州牛肉面',
                  price: '¥15',
                  image: 'assets/images/noodle.jpg',
                ),
                const _DishRow(
                  name: '麻辣香锅（自选）',
                  price: '¥22',
                  image: 'assets/images/malatang.jpg',
                ),
                const _DishRow(
                  name: '鸡蛋灌饼',
                  price: '¥8',
                  image: 'assets/images/breakfast.jpg',
                  showDivider: false,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        favorite: _favorite,
        onToggleFavorite: _toggleFavorite,
        onDrawAgain: _drawAgain,
      ),
    );
  }

  /// 分割线：上下各 16 间距，1 px outlineVariant
  Widget _sectionDivider(ColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Divider(height: 1, thickness: 1, color: colors.outlineVariant),
    );
  }
}

/// 单行信息（高 56，底部 1 px 分割线）
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      height: 56,
      decoration: showDivider
          ? BoxDecoration(
              border: Border(bottom: BorderSide(color: colors.outlineVariant)),
            )
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: theme.textTheme.bodySmall!.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 菜品行：48 × 48 缩略图 + 名称 + 价格
class _DishRow extends StatelessWidget {
  const _DishRow({
    required this.name,
    required this.price,
    required this.image,
    this.showDivider = true,
  });

  final String name;
  final String price;
  final String image;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  image,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(name, style: theme.textTheme.bodyLarge),
              ),
              Text(
                price,
                style: theme.textTheme.bodySmall!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: colors.outlineVariant),
      ],
    );
  }
}

/// 底部固定操作栏（高 80，两个按钮各占一半）
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.favorite,
    required this.onToggleFavorite,
    required this.onDrawAgain,
  });

  final bool favorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDrawAgain;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: onToggleFavorite,
                child: Text(favorite ? '已收藏' : '收藏'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: onDrawAgain,
                child: const Text('再抽一次'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
