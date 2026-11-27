import 'package:flutter/material.dart';

import '../services/local_store.dart';

/// 个人中心页：用户信息、本地数据统计、设置列表、脚注
/// 统计数字与开关状态均从本地存储读取
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _favoriteCount = 0;
  int _historyCount = 0;
  int _bytes = 0;
  bool _autoOpen = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final Set<String> favorites = await LocalStore.getFavorites();
    final List<String> history = await LocalStore.getHistory();
    final bool autoOpen = await LocalStore.getAutoOpenDetail();
    final int bytes = await LocalStore.approxBytes();
    if (!mounted) return;

    setState(() {
      _favoriteCount = favorites.length;
      _historyCount = history.length;
      _autoOpen = autoOpen;
      _bytes = bytes;
    });
  }

  Future<void> _setAutoOpen(bool value) async {
    setState(() => _autoOpen = value);
    await LocalStore.setAutoOpenDetail(value);
  }

  Future<void> _clearData() async {
    await LocalStore.clearAll();
    await _loadData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已清除本地数据')),
    );
  }

  void _showDataInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('收藏、抽签历史与设置项均保存在本机（shared_preferences），不会上传服务器。')),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) {
      return '0B';
    }
    if (bytes < 1024) {
      return '${bytes}B';
    }
    return '${(bytes / 1024).toStringAsFixed(1)}K';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('个人中心')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 8),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 36,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('同学', style: text.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      '本地用户 · 数据仅保存在本机',
                      style: text.bodySmall!.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _Stat(value: '$_favoriteCount', label: '已收藏'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat(value: '$_historyCount', label: '抽签次数'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat(value: _formatBytes(_bytes), label: '本地占用'),
                ),
              ],
            ),
          ),
          _SettingRow(
            icon: Icons.favorite_border,
            label: '我的收藏',
            value: '$_favoriteCount',
          ),
          _SettingRow(
            icon: Icons.history,
            label: '抽签历史',
            value: '$_historyCount 条',
          ),
          _SettingRow(
            icon: Icons.bolt,
            label: '抽签后自动进入详情',
            switchValue: _autoOpen,
            onSwitchChanged: _setAutoOpen,
          ),
          _SettingRow(
            icon: Icons.storage,
            label: '本地数据说明',
            onTap: _showDataInfo,
          ),
          _SettingRow(
            icon: Icons.delete_outline,
            label: '清除本地数据',
            onTap: _clearData,
          ),
          const _SettingRow(
            icon: Icons.info_outline,
            label: '关于本应用',
            value: 'v1.0',
            showDivider: false,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '收藏、抽签历史与设置项保存在本机（shared_preferences），不上传服务器。',
              style: text.bodySmall!.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// 统计卡（圆角 12，surfaceContainer 背景）
class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Text(value, style: theme.textTheme.titleLarge),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall!.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 设置行（高 56，图标 24，文字 16/24）
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.label,
    this.value,
    this.switchValue,
    this.onSwitchChanged,
    this.onTap,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String? value;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitchChanged;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: showDivider
            ? BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.outlineVariant)),
              )
            : null,
        child: Row(
          children: <Widget>[
            Icon(icon, size: 24, color: colors.onSurfaceVariant),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: theme.textTheme.bodyLarge),
            ),
            if (switchValue != null)
              Switch(value: switchValue!, onChanged: onSwitchChanged)
            else ...<Widget>[
              if (value != null)
                Text(
                  value!,
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 20, color: colors.outline),
            ],
          ],
        ),
      ),
    );
  }
}
