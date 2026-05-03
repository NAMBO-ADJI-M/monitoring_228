class MediaModel {
  final int? id;
  final String name;
  final String type;
  final String logo;
  bool isSelected;

  MediaModel({
    this.id,
    required this.name,
    required this.type,
    required this.logo,
    this.isSelected = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'logo': logo,
      'isSelected': isSelected ? 1 : 0,
    };
  }

  factory MediaModel.fromMap(Map<String, dynamic> map) {
    return MediaModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      logo: map['logo'],
      isSelected: map['isSelected'] == 1,
    );
  }
}
