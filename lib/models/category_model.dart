import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  static List<CategoryModel> getCategories() {
    return [
      CategoryModel(
        id: 'makanan',
        name: 'Makanan & Minuman',
        icon: Icons.restaurant,
        color: Colors.orange,
      ),
      CategoryModel(
        id: 'transport',
        name: 'Transportasi',
        icon: Icons.directions_bus,
        color: Colors.blue,
      ),
      CategoryModel(
        id: 'hiburan',
        name: 'Hiburan',
        icon: Icons.movie,
        color: Colors.purple,
      ),
      CategoryModel(
        id: 'kuliah',
        name: 'Kuliah',
        icon: Icons.school,
        color: Colors.green,
      ),
      CategoryModel(
        id: 'belanja',
        name: 'Belanja',
        icon: Icons.shopping_bag,
        color: Colors.pink,
      ),
      CategoryModel(
        id: 'kesehatan',
        name: 'Kesehatan',
        icon: Icons.local_hospital,
        color: Colors.red,
      ),
      CategoryModel(
        id: 'lainnya',
        name: 'Lainnya',
        icon: Icons.more_horiz,
        color: Colors.grey,
      ),
    ];
  }

  static CategoryModel getById(String id) {
    return getCategories().firstWhere(
      (cat) => cat.id == id,
      orElse: () => getCategories().last,
    );
  }
}