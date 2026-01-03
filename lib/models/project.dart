import 'dart:convert';

class Project {
  final String id;
  final String name;
  final List<Dimension> dimensions;
  final DateTime date;

  Project({
    required this.id,
    required this.name,
    required this.dimensions,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dimensions': jsonEncode(dimensions.map((d) => d.toJson()).toList()),
      'date': date.toIso8601String(),
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      name: json['name'],
      dimensions: (jsonDecode(json['dimensions']) as List)
          .map((d) => Dimension.fromJson(d))
          .toList(),
      date: DateTime.parse(json['date']),
    );
  }
}

class Dimension {
  final double width;
  final double height;

  Dimension({
    required this.width,
    required this.height,
  });

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
    };
  }

  factory Dimension.fromJson(Map<String, dynamic> json) {
    return Dimension(
      width: json['width'],
      height: json['height'],
    );
  }
}
