class NetworkModel {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
  final bool isCash;

  NetworkModel({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.sortOrder,
    this.isCash = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
      'color_value': colorValue,
      'sort_order': sortOrder,
      'is_cash': isCash ? 1 : 0,
    };
  }

  factory NetworkModel.fromMap(Map<String, dynamic> map) {
    return NetworkModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      sortOrder: map['sort_order'] as int,
      isCash: (map['is_cash'] as int) == 1,
    );
  }

  NetworkModel copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
  }) {
    return NetworkModel(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isCash: isCash,
    );
  }
}
