import '../../domain/entities/about_block.dart';

class AboutBlockModel extends AboutBlock {
  const AboutBlockModel({
    required super.title,
    required super.body,
    required super.badgeValue,
    required super.badgeLabel,
    required super.imagePath,
  });

  factory AboutBlockModel.fromJson(Map<String, dynamic> json) {
    return AboutBlockModel(
      title: json['title'] as String,
      body: json['body'] as String,
      badgeValue: json['badgeValue'] as String,
      badgeLabel: json['badgeLabel'] as String,
      imagePath: json['image'] as String,
    );
  }
}
