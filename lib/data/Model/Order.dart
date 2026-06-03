import 'package:mart/data/Model/CartItem.dart';

class Order {
  String id;
  String userId;
  String userEmail;
  List<CartItem> items;
  double totalAmount;
  String status;
  String shippingAddress;
  String paymentMethod;
  DateTime orderDate;
  DateTime? deliveryDate;

  Order({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.orderDate,
    this.deliveryDate,
  });

  factory Order.fromMap(Map<String, dynamic> map, String id) {
    List<CartItem> items = [];
    if (map['items'] != null) {
      items = (map['items'] as List)
          .map((item) => CartItem.fromMap(item))
          .toList();
    }

    return Order(
      id: id,
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      items: items,
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      shippingAddress: map['shippingAddress'] ?? '',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      orderDate: map['orderDate'] != null
          ? DateTime.parse(map['orderDate'])
          : DateTime.now(),
      deliveryDate: map['deliveryDate'] != null
          ? DateTime.parse(map['deliveryDate'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'orderDate': orderDate.toIso8601String(),
      'deliveryDate': deliveryDate?.toIso8601String(),
    };
  }

  // Add reorder method
  List<CartItem> getReorderItems() {
    return items.map((item) => CartItem(
      productId: item.productId,
      productName: item.productName,
      price: item.price,
      quantity: item.quantity,
    )).toList();
  }
}