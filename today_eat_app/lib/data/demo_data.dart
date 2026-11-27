import '../models/food_item.dart';

/// 演示数据：4 个食堂 + 4 个菜品
const List<FoodItem> canteens = <FoodItem>[
  FoodItem(
    id: 'canteen_1',
    name: '一食堂',
    subtitle: '12 个窗口 · 距离 200 m',
    tag: '面食 · 快餐 · 麻辣烫',
    image: 'assets/images/canteen_a.jpg',
  ),
  FoodItem(
    id: 'canteen_2',
    name: '二食堂',
    subtitle: '8 个窗口 · 距离 350 m',
    tag: '盖饭 · 砂锅 · 早餐',
    image: 'assets/images/canteen_b.jpg',
  ),
  FoodItem(
    id: 'canteen_3',
    name: '三食堂（清真）',
    subtitle: '5 个窗口 · 距离 500 m',
    tag: '牛肉面 · 大盘鸡',
    image: 'assets/images/canteen_a.jpg',
  ),
  FoodItem(
    id: 'canteen_4',
    name: '教工餐厅',
    subtitle: '4 个窗口 · 距离 600 m',
    tag: '小炒 · 汤饭',
    image: 'assets/images/canteen_b.jpg',
  ),
];

const List<FoodItem> dishes = <FoodItem>[
  FoodItem(
    id: 'dish_1',
    name: '兰州牛肉面',
    subtitle: '一食堂 · 1 号窗口 · ¥15',
    tag: '面食 · 热汤',
    image: 'assets/images/noodle.jpg',
  ),
  FoodItem(
    id: 'dish_2',
    name: '黄焖鸡米饭',
    subtitle: '二食堂 · 3 号窗口 · ¥18',
    tag: '盖饭 · 微辣',
    image: 'assets/images/chicken.jpg',
  ),
  FoodItem(
    id: 'dish_3',
    name: '麻辣香锅',
    subtitle: '一食堂 · 6 号窗口 · ¥22',
    tag: '川湘 · 自选',
    image: 'assets/images/malatang.jpg',
  ),
  FoodItem(
    id: 'dish_4',
    name: '豆浆油条套餐',
    subtitle: '二食堂 · 早餐窗口 · ¥6',
    tag: '早餐 · 轻食',
    image: 'assets/images/breakfast.jpg',
  ),
];

/// 随机抽签候选池：食堂 + 菜品
List<FoodItem> get allItems => <FoodItem>[...canteens, ...dishes];
