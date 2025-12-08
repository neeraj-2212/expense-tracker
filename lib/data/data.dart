import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Map<String, dynamic> getCategoryUi(String category) {
  switch (category.toLowerCase()) {
    case 'medical':
      return {
        'color': Colors.green,
        'icon': const AssetImage('assets/hospital.png'),
      };

    case 'petrol':
      return {
        'color': Colors.red,
        'icon': const AssetImage('assets/petrol.png'),
      };

    case 'other':
      return {
        'color': Colors.yellow,
        'icon': const AssetImage('assets/arrow.png'),
      };

    case 'food':
      return {
        'color': Colors.purple,
        'icon': const AssetImage('assets/dish.png'),
      };

    default:
      return {
        'color': Colors.grey,
        'icon': const AssetImage('assets/arrow.png'),
      };
  }
}
Future<List<Map<String, dynamic>>> fetchTransactions() async {
  final QuerySnapshot snapshot =
  await FirebaseFirestore.instance.collection('budget').orderBy('date', descending: true).get();

  return snapshot.docs.map((doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Get UI color + icon according to category
    final ui = getCategoryUi(data['category']);

    return {
      'category': data['category'],
      'expense': data['expense'], //totalAmount
      'date': data['date'],
      'color': ui['color'],
        'icon': ui['icon'],
    };
  }).toList();
}

List<Map<String,dynamic>> transactionsData = [];

  // {
  //   'icon': Icons.fastfood,
  //   'color':Colors.yellow[700],
  //   'name': 'Food',
  //   'totalAmount': '-Rs. 45.00',
  //   'date': 'Today',
  //
  // },
  // {
  //   'icon': Icons.shopping_bag_outlined,
  //   'color':Colors.purple,
  //   'name': 'Shopping',
  //   'totalAmount': '-Rs. 230.00',
  //   'date': 'Today',
  //
  // },
  // {
  //   'icon': Icons.health_and_safety,
  //   'color':Colors.green,
  //   'name': 'Health',
  //   'totalAmount': '-Rs. 79.00',
  //   'date': 'Yesterday',
  //
  // },
  // {
  //   'icon': Icons.pedal_bike_outlined,
  //   'color':Colors.red,
  //   'name': 'Petrol',
  //   'totalAmount': '-Rs. 200.00',
  //   'date': 'Yesterday',
  //
  // },
