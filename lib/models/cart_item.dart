import 'product.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, required this.quantity});

  CartItem copyWith({Product? product, int? quantity}) =>
      CartItem(product: product ?? this.product, quantity: quantity ?? this.quantity);

  int get lineTotal => product.price * quantity;
}

class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final int quantity;
  final int unitPrice;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
  });

  int get lineTotal => quantity * unitPrice;

  Map<String, dynamic> toMap(String orderId) => {
        'order_id': orderId,
        'product_id': productId,
        'quantity': quantity,
        'unit_price': unitPrice,
      };
}

class OrderModel {
  final String id;
  final String userId;
  final int totalAmount;
  final String status;
  final String deliveryAddress;
  final String phone;
  final DateTime createdAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.deliveryAddress,
    required this.phone,
    required this.createdAt,
    this.items = const [],
  });

  OrderModel copyWith({List<OrderItemModel>? items, String? status}) => OrderModel(
        id: id,
        userId: userId,
        totalAmount: totalAmount,
        status: status ?? this.status,
        deliveryAddress: deliveryAddress,
        phone: phone,
        createdAt: createdAt,
        items: items ?? this.items,
      );
}
