/// 食堂 / 菜品的展示数据模型
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.tag,
    required this.image,
  });

  /// 本地存储用的唯一标识
  final String id;
  final String name;
  final String subtitle;
  final String tag;
  final String image;
}
