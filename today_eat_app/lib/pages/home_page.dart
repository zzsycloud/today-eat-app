import 'dart:math';

import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/food_item.dart';
import '../services/local_store.dart';
import 'detail_page.dart';
import 'profile_page.dart';

/// 首页列表页：食堂 + 菜品分组列表，右下角随机抽签入口
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static final Random _random = Random();

  void _openDetail(BuildContext context, FoodItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => DetailPage(item: item),
      ),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => const ProfilePage()),
    );
  }

  /// 从食堂 + 菜品中随机抽一个，写入本地历史后再按设置决定是否进入详情
  Future<void> _randomDraw(BuildContext context) async {
    final List<FoodItem> pool = allItems;
    final FoodItem item = pool[_random.nextInt(pool.length)];

    await LocalStore.addHistory(item.name);
    final bool autoOpen = await LocalStore.getAutoOpenDetail();
    if (!context.mounted) return;

    if (autoOpen) {
      _openDetail(context, item);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('本次抽中：${item.name}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('今天吃什么'),
        actions: <Widget>[
          IconButton(
            tooltip: '个人中心',
            onPressed: () => _openProfile(context),
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.person,
                size: 18,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        children: <Widget>[
          const _SearchField(),
          _SectionHead(title: '食堂', count: '${canteens.length} 个'),
          for (final FoodItem item in canteens)
            _FoodCard(item: item, onTap: () => _openDetail(context, item)),
          _SectionHead(title: '菜品', count: '${dishes.length} 个'),
          for (final FoodItem item in dishes)
            _FoodCard(item: item, onTap: () => _openDetail(context, item)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _randomDraw(context),
        label: const Text('随机抽签'),
      ),
    );
  }
}

/// 搜索框（Outlined TextField，使用默认高度 56 与圆角 4）
class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: TextField(
        decoration: InputDecoration(
          hintText: '搜索食堂 / 菜品',
          prefixIcon: Icon(Icons.search, size: 24),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
    );
  }
}

/// 分组标题
class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, required this.count});

  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: <Widget>[
          Text(title, style: theme.textTheme.titleMedium),
          const Spacer(),
          Text(
            count,
            style: theme.textTheme.labelMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 列表卡片（Card 默认 margin 4 / 圆角 12 / elevation 1 / surfaceContainerLow）
class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.item, required this.onTap});

  final FoodItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.all(4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  item.image,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.tag,
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 24, color: colors.outline),
            ],
          ),
        ),
      ),
    );
  }
}
