class AvatarParams {
  final String gender;
  final String hairColorHex;
  final String eyeColorHex;
  final String bodyType;
  final String outfitStyle;
  final String pose;

  AvatarParams({
    required this.gender,
    required this.hairColorHex,
    required this.eyeColorHex,
    required this.bodyType,
    required this.outfitStyle,
    required this.pose,
  });

  Map<String, dynamic> toJson() => {
        'gender': gender,
        'hairColor': hairColorHex,
        'eyeColor': eyeColorHex,
        'bodyType': bodyType,
        'outfit': outfitStyle,
        'pose': pose,
      };
}

/// A simple mapper that converts profile fields into avatar params suitable
/// for an avatar generation pipeline (Ready Player Me Pipeline API).
class AvatarMapper {
  static final Map<String, String> _colorMap = {
    'black': '#000000',
    'brown': '#6B4423',
    'brunette': '#6B4423',
    'blonde': '#F6E27F',
    'blond': '#F6E27F',
    'red': '#C04000',
    'ginger': '#C04000',
    'gray': '#9B9B9B',
    'white': '#FFFFFF',
  };

  static String _mapColor(String? input) {
    if (input == null) return '#000000';
    final key = input.toLowerCase();
    return _colorMap.entries.firstWhere((e) => key.contains(e.key), orElse: () => const MapEntry('', '#000000')).value;
  }

  static String _mapGender(String? gender) {
    final g = (gender ?? '').toLowerCase();
    if (g.contains('male')) return 'male';
    if (g.contains('female')) return 'female';
    return 'neutral';
  }

  static String _mapBodyType(String? body) {
    final b = (body ?? '').toLowerCase();
    if (b.contains('athletic')) return 'athletic';
    if (b.contains('slim') || b.contains('thin')) return 'slim';
    if (b.contains('curvy') || b.contains('plus')) return 'curvy';
    return 'average';
  }

  static String _mapOutfit(String? personality) {
    final p = (personality ?? '').toLowerCase();
    if (p.contains('adventurous') || p.contains('bold')) return 'streetwear';
    if (p.contains('artistic') || p.contains('expressive')) return 'creative';
    if (p.contains('reserved') || p.contains('calm')) return 'minimal';
    return 'casual';
  }

  static String _mapPose(String? confidence) {
    final c = (confidence ?? '').toLowerCase();
    if (c.contains('high') || c.contains('confident')) return 'confident';
    if (c.contains('low') || c.contains('shy')) return 'relaxed';
    return 'neutral';
  }

  static AvatarParams mapFromProfile(Map<String, dynamic> profile) {
    return AvatarParams(
      gender: _mapGender(profile['gender'] as String?),
      hairColorHex: _mapColor(profile['hairColor'] as String?),
      eyeColorHex: _mapColor(profile['eyeColor'] as String?),
      bodyType: _mapBodyType(profile['bodyType'] as String?),
      outfitStyle: _mapOutfit(profile['personalityType'] as String?),
      pose: _mapPose(profile['confidenceLevel'] as String?),
    );
  }
}
