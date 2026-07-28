enum ProceduralEffectKind { dust, scratch, sunRay }

class ProceduralEffectStyle {
  const ProceduralEffectStyle({
    required this.id,
    required this.name,
    required this.kind,
    required this.defaultOpacity,
    required this.defaultScale,
    required this.defaultRotation,
    required this.defaultX,
    required this.defaultY,
  });

  final String id;
  final String name;
  final ProceduralEffectKind kind;
  final double defaultOpacity;
  final double defaultScale;
  final double defaultRotation;
  final double defaultX;
  final double defaultY;
}

const List<ProceduralEffectStyle> dustStyles = <ProceduralEffectStyle>[
  ProceduralEffectStyle(
    id: 'light_dust',
    name: 'Hafif Toz',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .25,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'dense_dust',
    name: 'Yoğun Toz',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .55,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'white_film_dust',
    name: 'Beyaz Film Tozu',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .45,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'dark_particles',
    name: 'Karanlık Parçacık',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .38,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'edge_dust',
    name: 'Kenar Tozu',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .42,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'old_negative',
    name: 'Eski Negatif',
    kind: ProceduralEffectKind.dust,
    defaultOpacity: .48,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
];

const List<ProceduralEffectStyle> scratchStyles = <ProceduralEffectStyle>[
  ProceduralEffectStyle(
    id: 'thin_vertical',
    name: 'İnce Dikey',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .32,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'old_film',
    name: 'Eski Film',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .45,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'random_scratch',
    name: 'Rastgele Çizik',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .4,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'projector',
    name: 'Projektör',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .5,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'burn_line',
    name: 'Yanık Çizgi',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .48,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
  ProceduralEffectStyle(
    id: 'worn_negative',
    name: 'Yıpranmış Negatif',
    kind: ProceduralEffectKind.scratch,
    defaultOpacity: .52,
    defaultScale: 1,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .5,
  ),
];

const List<ProceduralEffectStyle> sunRayStyles = <ProceduralEffectStyle>[
  ProceduralEffectStyle(
    id: 'morning_light',
    name: 'Sabah Işığı',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .35,
    defaultScale: 1,
    defaultRotation: 20,
    defaultX: .2,
    defaultY: .15,
  ),
  ProceduralEffectStyle(
    id: 'window_top_left',
    name: 'Sol Üst Pencere',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .4,
    defaultScale: 1,
    defaultRotation: 35,
    defaultX: .1,
    defaultY: .1,
  ),
  ProceduralEffectStyle(
    id: 'warm_top_right',
    name: 'Sağ Üst Sıcak Işık',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .42,
    defaultScale: 1,
    defaultRotation: -35,
    defaultX: .9,
    defaultY: .1,
  ),
  ProceduralEffectStyle(
    id: 'golden_hour',
    name: 'Altın Saat',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .48,
    defaultScale: 1.2,
    defaultRotation: 10,
    defaultX: .25,
    defaultY: .35,
  ),
  ProceduralEffectStyle(
    id: 'lens_halo',
    name: 'Lens Halesi',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .3,
    defaultScale: .8,
    defaultRotation: 0,
    defaultX: .7,
    defaultY: .3,
  ),
  ProceduralEffectStyle(
    id: 'bright_flash',
    name: 'Parlak Flaş',
    kind: ProceduralEffectKind.sunRay,
    defaultOpacity: .38,
    defaultScale: .7,
    defaultRotation: 0,
    defaultX: .5,
    defaultY: .4,
  ),
];
