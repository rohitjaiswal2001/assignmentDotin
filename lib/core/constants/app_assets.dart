/// Single place for asset paths so a rename in the assets folder does not send
/// us hunting through widgets. Everything here was exported out of the Figma
/// file that came with the brief.
abstract final class AppAssets {
  static const String _organs = 'assets/images/organs';
  static const String _icons = 'assets/images/icons';
  static const String _glow = 'assets/images/glow';

  // hero renders
  static const String heart = '$_organs/heart.png';
  static const String lungs = '$_organs/lungs.png';
  static const String kidneys = '$_organs/kidneys.png';
  static const String brain = '$_organs/brain.png';
  static const String bones = '$_organs/bones.png';
  static const String stomach = '$_organs/stomach.png';
  static const String intestine = '$_organs/intestine.png';
  static const String liver = '$_organs/liver.png';
  static const String body = '$_organs/body.png';

  // drawer / inline icons
  static const String iconHeart = '$_icons/heart.png';
  static const String iconLungs = '$_icons/lungs.png';
  static const String iconKidneys = '$_icons/kidneys.png';
  static const String iconBrain = '$_icons/brain.png';
  static const String iconBones = '$_icons/bones.png';
  static const String iconStomach = '$_icons/stomach.png';
  static const String iconIntestine = '$_icons/intestine.png';
  static const String iconLiver = '$_icons/liver.png';
  static const String avatar = '$_icons/avatar.png';
  static const String dna = '$_icons/dna.png';

  // ambient light behind the organ, one per mood
  static const String glowRed = '$_glow/red.png';
  static const String glowGreen = '$_glow/green.png';
  static const String glowYellow = '$_glow/yellow.png';
  static const String glowBlue = '$_glow/blue.png';
}
