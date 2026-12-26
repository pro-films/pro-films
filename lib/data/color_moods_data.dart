import 'package:flutter/widgets.dart';

import '../core/models/models.dart';

/// Twelve calibrated film-emulation LUT presets rendered via `ColorFilter.matrix`.
/// Every matrix is exactly 20 values (4x5 RGBA transform with row 4 = alpha).
const List<ColorMoodPreset> kColorMoodPresets = <ColorMoodPreset>[
  // 1. RAW Clean
  ColorMoodPreset(
    id: 'raw_clean',
    name: 'RAW Clean',
    shortCode: 'RAW',
    filmStockRef: 'LINEAR REC.709',
    kelvinLabel: '5600K',
    description:
        'Uncolored sensor feed with zero tone bias for accurate exposure and focus checks.',
    swatchColors: <Color>[
      Color(0xFF1F2024),
      Color(0xFF7B7F89),
      Color(0xFFE6E7EA),
    ],
    matrix: <double>[
      1.00, 0.00, 0.00, 0.0, 0.0,
      0.00, 1.00, 0.00, 0.0, 0.0,
      0.00, 0.00, 1.00, 0.0, 0.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 2. Kodak Warm 2383
  ColorMoodPreset(
    id: 'kodak_2383',
    name: 'Kodak Warm 2383',
    shortCode: '2383',
    filmStockRef: 'KODAK 2383 PRINT',
    kelvinLabel: '4800K',
    description:
        'Rich theatrical print curve with sunlit amber skin tones and deep slate-teal shadows.',
    swatchColors: <Color>[
      Color(0xFF182529),
      Color(0xFFB87439),
      Color(0xFFF2C88B),
    ],
    matrix: <double>[
      1.12, 0.04, -0.02, 0.0, 8.0,
      0.02, 1.03, -0.01, 0.0, 2.0,
      -0.03, 0.02, 0.88, 0.0, -6.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 3. Tokyo Cyber Night
  ColorMoodPreset(
    id: 'tokyo_cyber',
    name: 'Tokyo Cyber Night',
    shortCode: 'CYBR',
    filmStockRef: 'TUNGSTEN 500T PUSH',
    kelvinLabel: '3400K',
    description:
        'Pushed tungsten night look pairing deep cyan wet-asphalt shadows with sharp neon separation.',
    swatchColors: <Color>[
      Color(0xFF0A1E29),
      Color(0xFF1E8FA8),
      Color(0xFFFF5C8A),
    ],
    matrix: <double>[
      0.94, -0.04, 0.14, 0.0, -6.0,
      -0.02, 1.04, 0.08, 0.0, -2.0,
      0.04, 0.10, 1.18, 0.0, 8.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 4. Noir Contrast
  ColorMoodPreset(
    id: 'noir_contrast',
    name: 'Noir Contrast',
    shortCode: 'NOIR',
    filmStockRef: 'DOUBLE-X 5222 B&W',
    kelvinLabel: 'MONO',
    description:
        'Punchy black-and-white silver emulsion with sculpted midtone falloff and deep crushed blacks.',
    swatchColors: <Color>[
      Color(0xFF0D0D0F),
      Color(0xFF5A5A62),
      Color(0xFFECECEE),
    ],
    matrix: <double>[
      0.295, 0.858, 0.097, 0.0, -26.0,
      0.295, 0.858, 0.097, 0.0, -26.0,
      0.295, 0.858, 0.097, 0.0, -26.0,
      0.000, 0.000, 0.000, 1.0, 0.0,
    ],
  ),

  // 5. Faded Vintage 16mm
  ColorMoodPreset(
    id: 'vintage_16mm',
    name: 'Faded Vintage 16mm',
    shortCode: '16MM',
    filmStockRef: 'EKTACHROME REVERSAL',
    kelvinLabel: '5100K',
    description:
        'Low-contrast archival 16mm grade with lifted milk-charcoal shadows and warm muted highlights.',
    swatchColors: <Color>[
      Color(0xFF342D28),
      Color(0xFF9C826B),
      Color(0xFFDFCEB8),
    ],
    matrix: <double>[
      0.86, 0.14, 0.04, 0.0, 18.0,
      0.06, 0.84, 0.06, 0.0, 15.0,
      0.04, 0.10, 0.72, 0.0, 12.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 6. Moody Emerald
  ColorMoodPreset(
    id: 'moody_emerald',
    name: 'Moody Emerald',
    shortCode: 'EMRL',
    filmStockRef: 'ANAMORPHIC 800T',
    kelvinLabel: '4100K',
    description:
        'Velvety emerald-jade shadow depth balanced against warm sodium and amber skin highlights.',
    swatchColors: <Color>[
      Color(0xFF0E211D),
      Color(0xFF2E6E5E),
      Color(0xFFD5A66A),
    ],
    matrix: <double>[
      0.88, 0.04, -0.02, 0.0, -4.0,
      0.04, 1.08, 0.04, 0.0, 4.0,
      -0.02, 0.10, 0.94, 0.0, -2.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 7. Cinestill 800T
  ColorMoodPreset(
    id: 'cinestill_800t',
    name: 'Cinestill 800T',
    shortCode: '800T',
    filmStockRef: 'VISION3 HALATION 800T',
    kelvinLabel: '3200K',
    description:
        'Tungsten-balanced midnight blues with subtle crimson halation glow on streetlamps and neon.',
    swatchColors: <Color>[
      Color(0xFF0C1826),
      Color(0xFF29608A),
      Color(0xFFE05245),
    ],
    matrix: <double>[
      1.04, -0.02, 0.06, 0.0, -2.0,
      -0.02, 1.00, 0.08, 0.0, -2.0,
      0.04, 0.08, 1.18, 0.0, 10.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 8. Golden Desert
  ColorMoodPreset(
    id: 'golden_desert',
    name: 'Golden Desert',
    shortCode: 'DUNE',
    filmStockRef: 'PORTRA 400 WARM',
    kelvinLabel: '5400K',
    description:
        'Sun-baked ochre sand tones, warm creamy highlights, and soft cinema-grade shadow compression.',
    swatchColors: <Color>[
      Color(0xFF3A281A),
      Color(0xFFC48B4A),
      Color(0xFFF5D8A8),
    ],
    matrix: <double>[
      1.16, 0.06, -0.04, 0.0, 10.0,
      0.04, 1.06, -0.02, 0.0, 6.0,
      -0.04, 0.02, 0.80, 0.0, -6.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 9. Fuji Velvia
  ColorMoodPreset(
    id: 'fuji_velvia',
    name: 'Fuji Velvia',
    shortCode: 'VELV',
    filmStockRef: 'VELVIA 50 SLIDE',
    kelvinLabel: '5500K',
    description:
        'Vivid landscape slide emulsion amplifying coastal teals, crisp skies, and punchy contrast.',
    swatchColors: <Color>[
      Color(0xFF0E2933),
      Color(0xFF28828F),
      Color(0xFFE3A668),
    ],
    matrix: <double>[
      1.18, -0.06, -0.04, 0.0, -8.0,
      -0.04, 1.16, -0.02, 0.0, -6.0,
      -0.02, -0.04, 1.22, 0.0, -4.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 10. Teal & Orange
  ColorMoodPreset(
    id: 'teal_orange',
    name: 'Teal & Orange',
    shortCode: 'T&O',
    filmStockRef: 'BLOCKBUSTER LUT',
    kelvinLabel: '4500K',
    description:
        'Classic complementary theatrical separation pushing shadows teal while skin pops warm amber.',
    swatchColors: <Color>[
      Color(0xFF0A2A32),
      Color(0xFF1F7A8C),
      Color(0xFFF08A3C),
    ],
    matrix: <double>[
      1.14, 0.02, -0.08, 0.0, 6.0,
      -0.02, 1.04, 0.02, 0.0, 0.0,
      -0.08, 0.06, 1.12, 0.0, 4.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 11. Arctic Silver
  ColorMoodPreset(
    id: 'arctic_silver',
    name: 'Arctic Silver',
    shortCode: 'ARCT',
    filmStockRef: 'BLEACH BYPASS',
    kelvinLabel: '6200K',
    description:
        'Steely desaturated metallic grade built for concrete garages, chrome bodywork, and sharp rain.',
    swatchColors: <Color>[
      Color(0xFF15191F),
      Color(0xFF6B7785),
      Color(0xFFDCE3EC),
    ],
    matrix: <double>[
      0.72, 0.24, 0.08, 0.0, -10.0,
      0.16, 0.80, 0.10, 0.0, -8.0,
      0.14, 0.22, 0.84, 0.0, -2.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),

  // 12. Velvet Rose
  ColorMoodPreset(
    id: 'velvet_rose',
    name: 'Velvet Rose',
    shortCode: 'ROSE',
    filmStockRef: 'CINEMA DUSK 200',
    kelvinLabel: '4400K',
    description:
        'Soft rose-tinted twilight warmth ideal for rooftop sunsets, portraits, and dreamy dusk reels.',
    swatchColors: <Color>[
      Color(0xFF281A24),
      Color(0xFF9C5E74),
      Color(0xFFF2C2C6),
    ],
    matrix: <double>[
      1.10, 0.04, 0.04, 0.0, 8.0,
      -0.02, 0.94, 0.02, 0.0, 2.0,
      0.04, 0.00, 1.02, 0.0, 8.0,
      0.00, 0.00, 0.00, 1.0, 0.0,
    ],
  ),
];
