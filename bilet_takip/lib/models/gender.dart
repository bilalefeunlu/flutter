import 'package:material_ui/material_ui.dart';

enum Gender {
  female('kadin', 'Kadın', Icons.female_rounded, Color(0xFFEC4899)),
  male('erkek', 'Erkek', Icons.male_rounded, Color(0xFF3B82F6)),
  unspecified(
    'belirtilmemis',
    'Belirtilmemiş',
    Icons.help_outline_rounded,
    Color(0xFF94A3B8),
  );

  const Gender(this.code, this.label, this.icon, this.color);

  final String code;
  final String label;
  final IconData icon;
  final Color color;

  static Gender fromCode(String? code) {
    return Gender.values.firstWhere(
      (gender) => gender.code == code,
      orElse: () => Gender.unspecified,
    );
  }
}
