import 'models.dart';

class VolumeFormat {
  static const double mlPerOz = 29.5735;

  static int mlFromOz(double oz) => (oz * mlPerOz).round();

  static double ozFromMl(int ml) => ml / mlPerOz;

  static String display(int volumeMl, VolumeUnit unit) {
    if (unit == VolumeUnit.ml) return '$volumeMl ml';
    final oz = ozFromMl(volumeMl);
    final rounded = oz.roundToDouble();
    final text = (oz - rounded).abs() < 0.05
        ? '${rounded.toInt()}'
        : oz.toStringAsFixed(1);
    return '$text oz';
  }

  static String displayCompact(int volumeMl, VolumeUnit unit) {
    if (unit == VolumeUnit.ml) return '$volumeMl';
    return displayOzCompact(volumeMl);
  }

  static String unitLabel(VolumeUnit unit) =>
      unit == VolumeUnit.ml ? 'ml' : 'oz';

  static String displayOzCompact(int volumeMl) {
    final oz = ozFromMl(volumeMl);
    final rounded = oz.roundToDouble();
    if ((oz - rounded).abs() < 0.05) return '${rounded.toInt()}';
    return oz.toStringAsFixed(1);
  }
}
