/// Single place for asset paths so a rename in the assets folder does not send
/// us hunting through widgets.
abstract final class AppAssets {
  static const String _organs = 'assets/images/organs';
  static const String _icons = 'assets/images/icons';

  static const String heart = '$_organs/heart.png';
  static const String bodyFront = '$_organs/body_front.png';
  static const String bodyBack = '$_organs/body_back.png';

  static const String iconHeart = '$_icons/heart.png';
  static const String iconLungs = '$_icons/lungs.png';
  static const String iconKidneys = '$_icons/kidneys.png';
  static const String iconBrain = '$_icons/brain.png';
  static const String iconBones = '$_icons/bones.png';
  static const String iconStomach = '$_icons/stomach.png';
  static const String iconIntestine = '$_icons/intestine.png';
}
