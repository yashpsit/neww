class Vehicle {
  final String? id;
  final String type;
  final String number;
  final String color;

  Vehicle({
    this.id,
    required this.type,
    required this.number,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'number': number,
    'color': color,
  };

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
    id: json['id']?.toString(),
    type: json['type'] ?? '',
    number: json['number'] ?? '',
    color: json['color'] ?? '',
  );
} 