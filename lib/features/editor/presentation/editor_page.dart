import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../../../domain/models/vintage_preset.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/preset_repository.dart';
import '../application/editor_controller.dart';
import '../application/editor_state.dart';
import '../domain/date_stamp_style.dart';
import '../domain/light_leak_style.dart';
import '../domain/photo_frame_style.dart';
import '../domain/procedural_effect_style.dart';
import '../../export/presentation/export_page.dart';
import 'widgets/crop_section.dart';
import 'widgets/date_stamp_section.dart';
import 'widgets/frame_section.dart';
import 'widgets/photo_effect_preview.dart';

class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({required this.session, super.key});

  final EditorSession session;

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage>
    with WidgetsBindingObserver {
  bool _showOriginal = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      ref.read(editorControllerProvider(widget.session).notifier).saveNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final EditorSession session = widget.session;
    final provider = editorControllerProvider(session);

    final EditorState editorState = ref.watch(provider);

    final EditorController controller = ref.read(provider.notifier);

    final bool hasActiveMode =
        editorState.isPositioningLight ||
        editorState.isPositioningDate ||
        editorState.isPositioningCrop ||
        editorState.positioningEffect != null;
    return PopScope(
      canPop: !hasActiveMode,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && hasActiveMode) {
          controller.closeActiveMode();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text(
            'Düzenle',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            IconButton(
              tooltip: 'Önceyi göster',
              onPressed: () {
                setState(() => _showOriginal = !_showOriginal);
              },
              icon: Icon(
                _showOriginal ? Icons.visibility : Icons.visibility_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Geri al',
              onPressed: editorState.canUndo ? controller.undo : null,
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'Yinele',
              onPressed: editorState.canRedo ? controller.redo : null,
              icon: const Icon(Icons.redo),
            ),
            IconButton(
              tooltip: 'Fotoğrafı dışa aktar',
              onPressed: () async {
                await controller.saveNow();
                if (!context.mounted) {
                  return;
                }
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExportPage(
                      session: session,
                      recipe: ref.read(provider).recipe,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.ios_share),
            ),
            PopupMenuButton<String>(
              tooltip: 'Daha fazla',
              onSelected: (value) async {
                if (value == 'preset') {
                  String presetName = '';

                  final String? name = await showDialog<String>(
                    context: context,
                    builder: (dialogContext) {
                      return AlertDialog(
                        title: const Text('Preset olarak kaydet'),
                        content: TextFormField(
                          autofocus: true,
                          maxLength: 50,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Preset adı',
                          ),
                          onChanged: (value) {
                            presetName = value;
                          },
                          onFieldSubmitted: (value) {
                            final String normalized = value.trim();
                            if (normalized.isNotEmpty) {
                              Navigator.of(dialogContext).pop(normalized);
                            }
                          },
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            child: const Text('Vazgeç'),
                          ),
                          FilledButton(
                            onPressed: () {
                              final String normalized = presetName.trim();
                              if (normalized.isNotEmpty) {
                                Navigator.of(dialogContext).pop(normalized);
                              }
                            },
                            child: const Text('Kaydet'),
                          ),
                        ],
                      );
                    },
                  );

                  if (!context.mounted || name == null) {
                    return;
                  }

                  try {
                    await ref
                        .read(presetRepositoryProvider)
                        .create(
                          name: name.trim(),
                          source: ref.read(provider).recipe,
                        );

                    if (!context.mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '“${name.trim()}” preset olarak kaydedildi.',
                        ),
                      ),
                    );
                  } catch (error) {
                    if (!context.mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Preset kaydedilemedi: $error')),
                    );
                  }
                  return;
                }
                if (value != 'reset') return;
                final bool confirmed =
                    await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Tüm düzenlemeler kaldırılsın mı?'),
                        content: const Text(
                          'Bu işlem fotoğrafı orijinal hâline döndürür.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: const Text('Vazgeç'),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: const Text('Sıfırla'),
                          ),
                        ],
                      ),
                    ) ??
                    false;
                if (confirmed) controller.resetAll();
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(
                  value: 'preset',
                  child: Text('Preset olarak kaydet'),
                ),
                PopupMenuItem<String>(
                  value: 'reset',
                  child: Text('Tümünü Sıfırla'),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Taslağı kaydet',
              onPressed: editorState.isSaving
                  ? null
                  : () async {
                      await controller.saveNow();

                      if (!context.mounted) {
                        return;
                      }

                      final EditorState savedState = ref.read(provider);

                      final String message = savedState.saveError == null
                          ? 'Taslak kaydedildi.'
                          : 'Taslak kaydedilemedi: '
                                '${savedState.saveError}';

                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(message)));
                    },
              icon: editorState.isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Önce ve sonra karşılaştırması',
                  hint: 'Orijinal fotoğrafı görmek için basılı tutun',
                  child: Listener(
                    onPointerDown: (_) => controller.beginEditTransaction(),
                    onPointerUp: (_) => controller.commitEditTransaction(),
                    onPointerCancel: (_) => controller.cancelEditTransaction(),
                    child: GestureDetector(
                      onLongPressStart: (_) {
                        setState(() => _showOriginal = true);
                      },
                      onLongPressEnd: (_) {
                        setState(() => _showOriginal = false);
                      },
                      child: PhotoEffectPreview(
                        photoPath: session.photo.previewPath,
                        imageWidth: session.photo.width,
                        imageHeight: session.photo.height,
                        recipe: _showOriginal
                            ? EditRecipe.initial().copyWith(
                                cropGeometryVersion:
                                    editorState.recipe.cropGeometryVersion,
                                cropLeft: editorState.recipe.cropLeft,
                                cropTop: editorState.recipe.cropTop,
                                cropRight: editorState.recipe.cropRight,
                                cropBottom: editorState.recipe.cropBottom,
                                rotationQuarterTurns:
                                    editorState.recipe.rotationQuarterTurns,
                              )
                            : editorState.recipe,
                        grainSeed: createStableEffectSeed(
                          session.photo.projectId,
                        ),
                        lightPositioningEnabled:
                            !_showOriginal && editorState.isPositioningLight,
                        datePositioningEnabled:
                            !_showOriginal && editorState.isPositioningDate,
                        cropPositioningEnabled:
                            !_showOriginal && editorState.isPositioningCrop,
                        proceduralPositioningKind: _showOriginal
                            ? null
                            : editorState.positioningEffect,
                        onLightPositionChanged: (position) {
                          controller.updateLightLeakPosition(
                            x: position.dx,
                            y: position.dy,
                          );
                        },
                        onDatePositionChanged: (position) {
                          controller.updateDatePosition(
                            x: position.dx,
                            y: position.dy,
                          );
                        },
                        onCropRectChanged: controller.updateCropRect,
                        onProceduralPositionChanged: (position) {
                          final ProceduralEffectKind? kind =
                              editorState.positioningEffect;
                          if (kind != null) {
                            controller.updateProceduralEffect(
                              kind: kind,
                              x: position.dx,
                              y: position.dy,
                            );
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              _EditorPanel(
                controller: controller,
                photoPath: session.photo.previewPath,
                projectId: session.photo.projectId,
                state: editorState,
                onBrightnessChanged: controller.updateBrightness,
                onContrastChanged: controller.updateContrast,
                onSaturationChanged: controller.updateSaturation,
                onWarmthChanged: controller.updateWarmth,
                onFadeChanged: controller.updateFade,
                onGrainChanged: controller.updateGrainAmount,
                onVignetteChanged: controller.updateVignetteAmount,
                onResetFilm: controller.resetFilmEffects,
                onPresetSelected: controller.applyPreset,
                onLightLeakSelected: controller.selectLightLeak,
                onLightLeakOpacityChanged: controller.updateLightLeakOpacity,
                onLightLeakScaleChanged: controller.updateLightLeakScale,
                onLightLeakRotationChanged: controller.updateLightLeakRotation,
                onLightLeakOffsetXChanged: controller.updateLightLeakOffsetX,
                onLightLeakOffsetYChanged: controller.updateLightLeakOffsetY,
                onLightPositioningChanged: controller.setLightPositioning,
                onResetLight: controller.resetLightLeak,
                onDateEnabledChanged: controller.setDateEnabled,
                onUseTodayDate: controller.useTodayDate,
                onDateIncludeTimeChanged: controller.setDateIncludeTime,
                onDateTextChanged: controller.updateDateText,
                onDateStyleSelected: controller.selectDateStyle,
                onDatePositioningChanged: controller.setDatePositioning,
                onResetDate: controller.resetDateStamp,
                onFrameStyleSelected: controller.selectPhotoFrame,
                onFrameOpacityChanged: controller.updateFrameOpacity,
                onResetFrame: controller.resetPhotoFrame,
                onCropRatioSelected: controller.selectCropRatio,
                onRotateCropLeft: controller.rotateCropLeft,
                onRotateCropRight: controller.rotateCropRight,
                onCropPositioningChanged: controller.setCropPositioning,
                onResetCrop: controller.resetCropAndRotation,
                onEditStart: controller.beginEditTransaction,
                onEditCommit: controller.commitEditTransaction,
                onEditCancel: controller.cancelEditTransaction,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _EditorSection {
  presets,
  adjustments,
  film,
  light,
  sun,
  dust,
  scratch,
  date,
  frame,
  crop,
}

class _EditorPanel extends StatefulWidget {
  const _EditorPanel({
    required this.controller,
    required this.photoPath,
    required this.projectId,
    required this.state,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onWarmthChanged,
    required this.onFadeChanged,
    required this.onGrainChanged,
    required this.onVignetteChanged,
    required this.onResetFilm,
    required this.onPresetSelected,
    required this.onLightLeakSelected,
    required this.onLightLeakOpacityChanged,
    required this.onLightLeakScaleChanged,
    required this.onLightLeakRotationChanged,
    required this.onLightLeakOffsetXChanged,
    required this.onLightLeakOffsetYChanged,
    required this.onLightPositioningChanged,
    required this.onResetLight,
    required this.onDateEnabledChanged,
    required this.onUseTodayDate,
    required this.onDateIncludeTimeChanged,
    required this.onDateTextChanged,
    required this.onDateStyleSelected,
    required this.onDatePositioningChanged,
    required this.onResetDate,
    required this.onFrameStyleSelected,
    required this.onFrameOpacityChanged,
    required this.onResetFrame,
    required this.onCropRatioSelected,
    required this.onRotateCropLeft,
    required this.onRotateCropRight,
    required this.onCropPositioningChanged,
    required this.onResetCrop,
    required this.onEditStart,
    required this.onEditCommit,
    required this.onEditCancel,
  });

  final EditorController controller;
  final String photoPath;
  final String projectId;
  final EditorState state;

  final ValueChanged<double> onBrightnessChanged;

  final ValueChanged<double> onContrastChanged;

  final ValueChanged<double> onSaturationChanged;

  final ValueChanged<double> onWarmthChanged;

  final ValueChanged<double> onFadeChanged;

  final ValueChanged<double> onGrainChanged;

  final ValueChanged<double> onVignetteChanged;

  final VoidCallback onResetFilm;

  final ValueChanged<VintagePreset> onPresetSelected;

  final ValueChanged<LightLeakStyle?> onLightLeakSelected;

  final ValueChanged<double> onLightLeakOpacityChanged;

  final ValueChanged<double> onLightLeakScaleChanged;

  final ValueChanged<double> onLightLeakRotationChanged;

  final ValueChanged<double> onLightLeakOffsetXChanged;

  final ValueChanged<double> onLightLeakOffsetYChanged;

  final ValueChanged<bool> onLightPositioningChanged;

  final VoidCallback onResetLight;

  final ValueChanged<bool> onDateEnabledChanged;

  final VoidCallback onUseTodayDate;
  final ValueChanged<bool> onDateIncludeTimeChanged;

  final ValueChanged<String> onDateTextChanged;

  final ValueChanged<DateStampStyle> onDateStyleSelected;

  final ValueChanged<bool> onDatePositioningChanged;

  final VoidCallback onResetDate;

  final ValueChanged<PhotoFrameStyle?> onFrameStyleSelected;

  final ValueChanged<double> onFrameOpacityChanged;

  final VoidCallback onResetFrame;

  final ValueChanged<String> onCropRatioSelected;

  final VoidCallback onRotateCropLeft;
  final VoidCallback onRotateCropRight;

  final ValueChanged<bool> onCropPositioningChanged;

  final VoidCallback onResetCrop;
  final VoidCallback onEditStart;
  final VoidCallback onEditCommit;
  final VoidCallback onEditCancel;

  @override
  State<_EditorPanel> createState() {
    return _EditorPanelState();
  }
}

class _EditorPanelState extends State<_EditorPanel> {
  _EditorSection _activeSection = _EditorSection.adjustments;

  void _selectSection(_EditorSection section) {
    if (section != _EditorSection.light) {
      widget.onLightPositioningChanged(false);
    }

    if (section != _EditorSection.date) {
      widget.onDatePositioningChanged(false);
    }

    if (section != _EditorSection.crop) {
      widget.onCropPositioningChanged(false);
    }

    final ProceduralEffectKind? activeEffect = widget.state.positioningEffect;
    final _EditorSection? effectSection = switch (activeEffect) {
      ProceduralEffectKind.sunRay => _EditorSection.sun,
      ProceduralEffectKind.dust => _EditorSection.dust,
      ProceduralEffectKind.scratch => _EditorSection.scratch,
      null => null,
    };
    if (activeEffect != null && section != effectSection) {
      widget.controller.setProceduralPositioning(activeEffect, false);
    }

    setState(() {
      _activeSection = section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget activeContent = switch (_activeSection) {
      _EditorSection.presets => _PresetsSection(
        photoPath: widget.photoPath,
        projectId: widget.projectId,
        recipe: widget.state.recipe,
        onPresetSelected: widget.onPresetSelected,
        onStoredPresetSelected: widget.controller.applyStoredPreset,
      ),
      _EditorSection.adjustments => _AdjustmentsSection(
        recipe: widget.state.recipe,
        onBrightnessChanged: widget.onBrightnessChanged,
        onContrastChanged: widget.onContrastChanged,
        onSaturationChanged: widget.onSaturationChanged,
        onWarmthChanged: widget.onWarmthChanged,
        onFadeChanged: widget.onFadeChanged,
      ),
      _EditorSection.film => _FilmSection(
        recipe: widget.state.recipe,
        onGrainChanged: widget.onGrainChanged,
        onVignetteChanged: widget.onVignetteChanged,
        onReset: widget.onResetFilm,
      ),
      _EditorSection.light => _LightSection(
        recipe: widget.state.recipe,
        isPositioning: widget.state.isPositioningLight,
        onStyleSelected: widget.onLightLeakSelected,
        onOpacityChanged: widget.onLightLeakOpacityChanged,
        onScaleChanged: widget.onLightLeakScaleChanged,
        onRotationChanged: widget.onLightLeakRotationChanged,
        onOffsetXChanged: widget.onLightLeakOffsetXChanged,
        onOffsetYChanged: widget.onLightLeakOffsetYChanged,
        onPositioningChanged: widget.onLightPositioningChanged,
        onReset: widget.onResetLight,
      ),
      _EditorSection.sun => _ProceduralEffectSection(
        kind: ProceduralEffectKind.sunRay,
        recipe: widget.state.recipe,
        styles: sunRayStyles,
        controller: widget.controller,
        isPositioning:
            widget.state.positioningEffect == ProceduralEffectKind.sunRay,
      ),
      _EditorSection.dust => _ProceduralEffectSection(
        kind: ProceduralEffectKind.dust,
        recipe: widget.state.recipe,
        styles: dustStyles,
        controller: widget.controller,
        isPositioning:
            widget.state.positioningEffect == ProceduralEffectKind.dust,
      ),
      _EditorSection.scratch => _ProceduralEffectSection(
        kind: ProceduralEffectKind.scratch,
        recipe: widget.state.recipe,
        styles: scratchStyles,
        controller: widget.controller,
        isPositioning:
            widget.state.positioningEffect == ProceduralEffectKind.scratch,
      ),
      _EditorSection.date => DateStampSection(
        recipe: widget.state.recipe,
        isPositioning: widget.state.isPositioningDate,
        onEnabledChanged: widget.onDateEnabledChanged,
        onUseToday: widget.onUseTodayDate,
        onIncludeTimeChanged: widget.onDateIncludeTimeChanged,
        onTextChanged: widget.onDateTextChanged,
        onStyleSelected: widget.onDateStyleSelected,
        onPositioningChanged: widget.onDatePositioningChanged,
        onReset: widget.onResetDate,
      ),
      _EditorSection.frame => FrameSection(
        photoPath: widget.photoPath,
        recipe: widget.state.recipe,
        onStyleSelected: widget.onFrameStyleSelected,
        onOpacityChanged: widget.onFrameOpacityChanged,
        onReset: widget.onResetFrame,
      ),
      _EditorSection.crop => CropSection(
        recipe: widget.state.recipe,
        isPositioning: widget.state.isPositioningCrop,
        onRatioSelected: widget.onCropRatioSelected,
        onRotateLeft: widget.onRotateCropLeft,
        onRotateRight: widget.onRotateCropRight,
        onPositioningChanged: widget.onCropPositioningChanged,
        onReset: widget.onResetCrop,
      ),
    };

    return Listener(
      onPointerDown: (_) => widget.onEditStart(),
      onPointerUp: (_) => widget.onEditCommit(),
      onPointerCancel: (_) => widget.onEditCancel(),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              children: [
                _SaveStatusRow(state: widget.state),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: KeyedSubtree(
                    key: ValueKey(_activeSection),
                    child: activeContent,
                  ),
                ),
                const Divider(height: 24),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _EditorTool(
                        icon: Icons.filter_vintage_outlined,
                        label: 'Filtreler',
                        isActive: _activeSection == _EditorSection.presets,
                        onTap: () {
                          _selectSection(_EditorSection.presets);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.sunny_snowing,
                        label: 'Güneş',
                        isActive: _activeSection == _EditorSection.sun,
                        onTap: () => _selectSection(_EditorSection.sun),
                      ),
                      _EditorTool(
                        icon: Icons.blur_on,
                        label: 'Toz',
                        isActive: _activeSection == _EditorSection.dust,
                        onTap: () => _selectSection(_EditorSection.dust),
                      ),
                      _EditorTool(
                        icon: Icons.texture,
                        label: 'Çizik',
                        isActive: _activeSection == _EditorSection.scratch,
                        onTap: () => _selectSection(_EditorSection.scratch),
                      ),
                      _EditorTool(
                        icon: Icons.tune,
                        label: 'Ayarlar',
                        isActive: _activeSection == _EditorSection.adjustments,
                        onTap: () {
                          _selectSection(_EditorSection.adjustments);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.grain,
                        label: 'Film',
                        isActive: _activeSection == _EditorSection.film,
                        onTap: () {
                          _selectSection(_EditorSection.film);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.wb_sunny_outlined,
                        label: 'Işık',
                        isActive: _activeSection == _EditorSection.light,
                        onTap: () {
                          _selectSection(_EditorSection.light);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.calendar_today_outlined,
                        label: 'Tarih',
                        isActive: _activeSection == _EditorSection.date,
                        onTap: () {
                          _selectSection(_EditorSection.date);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.crop_square_outlined,
                        label: 'Çerçeve',
                        isActive: _activeSection == _EditorSection.frame,
                        onTap: () {
                          _selectSection(_EditorSection.frame);
                        },
                      ),
                      _EditorTool(
                        icon: Icons.crop_rotate,
                        label: 'Kırp',
                        isActive: _activeSection == _EditorSection.crop,
                        onTap: () {
                          _selectSection(_EditorSection.crop);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdjustmentsSection extends StatelessWidget {
  const _AdjustmentsSection({
    required this.recipe,
    required this.onBrightnessChanged,
    required this.onContrastChanged,
    required this.onSaturationChanged,
    required this.onWarmthChanged,
    required this.onFadeChanged,
  });

  final EditRecipe recipe;

  final ValueChanged<double> onBrightnessChanged;

  final ValueChanged<double> onContrastChanged;

  final ValueChanged<double> onSaturationChanged;

  final ValueChanged<double> onWarmthChanged;

  final ValueChanged<double> onFadeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdjustmentSlider(
          label: 'Parlaklık',
          icon: Icons.brightness_6_outlined,
          value: recipe.brightness,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onBrightnessChanged,
        ),
        _AdjustmentSlider(
          label: 'Kontrast',
          icon: Icons.contrast,
          value: recipe.contrast,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onContrastChanged,
        ),
        _AdjustmentSlider(
          label: 'Doygunluk',
          icon: Icons.palette_outlined,
          value: recipe.saturation,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onSaturationChanged,
        ),
        _AdjustmentSlider(
          label: 'Sıcaklık',
          icon: Icons.thermostat_outlined,
          value: recipe.warmth,
          minimum: -1,
          maximum: 1,
          divisions: 200,
          showPlusSign: true,
          onChanged: onWarmthChanged,
        ),
        _AdjustmentSlider(
          label: 'Fade',
          icon: Icons.blur_on_outlined,
          value: recipe.fade,
          minimum: 0,
          maximum: 1,
          divisions: 100,
          showPlusSign: false,
          onChanged: onFadeChanged,
        ),
      ],
    );
  }
}

class _FilmSection extends StatelessWidget {
  const _FilmSection({
    required this.recipe,
    required this.onGrainChanged,
    required this.onVignetteChanged,
    required this.onReset,
  });

  final EditRecipe recipe;

  final ValueChanged<double> onGrainChanged;

  final ValueChanged<double> onVignetteChanged;

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdjustmentSlider(
          label: 'Grain',
          icon: Icons.grain,
          value: recipe.grainAmount,
          minimum: 0,
          maximum: 1,
          divisions: 100,
          showPlusSign: false,
          onChanged: onGrainChanged,
        ),
        _AdjustmentSlider(
          label: 'Vignette',
          icon: Icons.center_focus_weak,
          value: recipe.vignetteAmount,
          minimum: 0,
          maximum: 1,
          divisions: 100,
          showPlusSign: false,
          onChanged: onVignetteChanged,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Film efektlerini sıfırla'),
          ),
        ),
      ],
    );
  }
}

class _LightSection extends StatelessWidget {
  const _LightSection({
    required this.recipe,
    required this.isPositioning,
    required this.onStyleSelected,
    required this.onOpacityChanged,
    required this.onScaleChanged,
    required this.onRotationChanged,
    required this.onOffsetXChanged,
    required this.onOffsetYChanged,
    required this.onPositioningChanged,
    required this.onReset,
  });

  final EditRecipe recipe;
  final bool isPositioning;

  final ValueChanged<LightLeakStyle?> onStyleSelected;

  final ValueChanged<double> onOpacityChanged;

  final ValueChanged<double> onScaleChanged;

  final ValueChanged<double> onRotationChanged;

  final ValueChanged<double> onOffsetXChanged;

  final ValueChanged<double> onOffsetYChanged;

  final ValueChanged<bool> onPositioningChanged;

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final bool hasSelectedLight = recipe.lightLeakId != null;

    return Column(
      children: [
        SizedBox(
          height: 105,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: builtInLightLeakStyles.length + 1,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (context, index) {
              if (index == 0) {
                return _LightLeakCard(
                  style: null,
                  isSelected: recipe.lightLeakId == null,
                  onTap: () {
                    onStyleSelected(null);
                  },
                );
              }

              final LightLeakStyle style = builtInLightLeakStyles[index - 1];

              return _LightLeakCard(
                style: style,
                isSelected: recipe.lightLeakId == style.id,
                onTap: () {
                  onStyleSelected(style);
                },
              );
            },
          ),
        ),
        if (!hasSelectedLight)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'Bir ışık efekti seçerek '
              'ayarları aç.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          )
        else ...[
          _AdjustmentSlider(
            label: 'Yoğunluk',
            icon: Icons.opacity,
            value: recipe.lightLeakOpacity,
            minimum: 0,
            maximum: 1,
            divisions: 100,
            showPlusSign: false,
            onChanged: onOpacityChanged,
          ),
          _AdjustmentSlider(
            label: 'Ölçek',
            icon: Icons.zoom_out_map,
            value: recipe.lightLeakScale,
            minimum: 0.5,
            maximum: 2.5,
            divisions: 200,
            showPlusSign: false,
            valueFormatter: (value) {
              return '${(value * 100).round()}%';
            },
            onChanged: onScaleChanged,
          ),
          _AdjustmentSlider(
            label: 'Döndür',
            icon: Icons.rotate_right,
            value: recipe.lightLeakRotation,
            minimum: -180,
            maximum: 180,
            divisions: 360,
            showPlusSign: false,
            valueFormatter: (value) {
              return '${value.round()}°';
            },
            onChanged: onRotationChanged,
          ),
          _AdjustmentSlider(
            label: 'Yatay',
            icon: Icons.swap_horiz,
            value: recipe.lightLeakOffsetX,
            minimum: 0,
            maximum: 1,
            divisions: 100,
            showPlusSign: false,
            valueFormatter: (value) {
              return '${(value * 100).round()}';
            },
            onChanged: onOffsetXChanged,
          ),
          _AdjustmentSlider(
            label: 'Dikey',
            icon: Icons.swap_vert,
            value: recipe.lightLeakOffsetY,
            minimum: 0,
            maximum: 1,
            divisions: 100,
            showPlusSign: false,
            valueFormatter: (value) {
              return '${(value * 100).round()}';
            },
            onChanged: onOffsetYChanged,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    onPositioningChanged(!isPositioning);
                  },
                  icon: Icon(
                    isPositioning ? Icons.check : Icons.touch_app_outlined,
                  ),
                  label: Text(
                    isPositioning ? 'Konumu tamamla' : 'Fotoğraf üzerinde taşı',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Işık efektini kaldır',
                onPressed: onReset,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LightLeakCard extends StatelessWidget {
  const _LightLeakCard({
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  final LightLeakStyle? style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      width: 88,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 78,
              height: 72,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: style == null
                    ? ColoredBox(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        child: const Center(child: Icon(Icons.block)),
                      )
                    : DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          gradient: style!.shape == LightLeakShape.radial
                              ? RadialGradient(
                                  colors: style!.colors,
                                  stops: style!.stops,
                                )
                              : LinearGradient(
                                  begin: style!.begin,
                                  end: style!.end,
                                  colors: style!.colors,
                                  stops: style!.stops,
                                ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              style?.name ?? 'Kapalı',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProceduralEffectSection extends StatelessWidget {
  const _ProceduralEffectSection({
    required this.kind,
    required this.recipe,
    required this.styles,
    required this.controller,
    required this.isPositioning,
  });

  final ProceduralEffectKind kind;
  final EditRecipe recipe;
  final List<ProceduralEffectStyle> styles;
  final EditorController controller;
  final bool isPositioning;

  @override
  Widget build(BuildContext context) {
    final String? selectedId = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustId,
      ProceduralEffectKind.scratch => recipe.scratchId,
      ProceduralEffectKind.sunRay => recipe.sunRayId,
    };
    final double opacity = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustOpacity,
      ProceduralEffectKind.scratch => recipe.scratchOpacity,
      ProceduralEffectKind.sunRay => recipe.sunRayOpacity,
    };
    final double scale = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustScale,
      ProceduralEffectKind.scratch => recipe.scratchScale,
      ProceduralEffectKind.sunRay => recipe.sunRayScale,
    };
    final double rotation = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustRotation,
      ProceduralEffectKind.scratch => recipe.scratchRotation,
      ProceduralEffectKind.sunRay => recipe.sunRayRotation,
    };
    final double x = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustOffsetX,
      ProceduralEffectKind.scratch => recipe.scratchOffsetX,
      ProceduralEffectKind.sunRay => recipe.sunRayOffsetX,
    };
    final double y = switch (kind) {
      ProceduralEffectKind.dust => recipe.dustOffsetY,
      ProceduralEffectKind.scratch => recipe.scratchOffsetY,
      ProceduralEffectKind.sunRay => recipe.sunRayOffsetY,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(
                label: const Text('Kapalı'),
                selected: selectedId == null,
                avatar: selectedId == null ? const Icon(Icons.check) : null,
                onSelected: (_) =>
                    controller.selectProceduralEffect(null, kind),
              ),
              const SizedBox(width: 8),
              ...styles.map(
                (style) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(style.name),
                    selected: selectedId == style.id,
                    avatar: selectedId == style.id
                        ? const Icon(Icons.check, size: 18)
                        : null,
                    onSelected: (_) =>
                        controller.selectProceduralEffect(style, kind),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (selectedId != null) ...[
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonalIcon(
              onPressed: () =>
                  controller.setProceduralPositioning(kind, !isPositioning),
              icon: Icon(
                isPositioning ? Icons.check : Icons.touch_app_outlined,
              ),
              label: Text(
                isPositioning ? 'Konumu tamamla' : 'Fotoğraf üzerinde taşı',
              ),
            ),
          ),
          _EffectSlider(
            label: 'Yoğunluk',
            value: opacity,
            min: 0,
            max: 1,
            onChanged: (value) =>
                controller.updateProceduralEffect(kind: kind, opacity: value),
          ),
          _EffectSlider(
            label: 'Ölçek',
            value: scale,
            min: .25,
            max: 4,
            onChanged: (value) =>
                controller.updateProceduralEffect(kind: kind, scale: value),
          ),
          _EffectSlider(
            label: 'Dönüş',
            value: rotation,
            min: -180,
            max: 180,
            onChanged: (value) =>
                controller.updateProceduralEffect(kind: kind, rotation: value),
          ),
          _EffectSlider(
            label: 'Yatay',
            value: x,
            min: 0,
            max: 1,
            onChanged: (value) =>
                controller.updateProceduralEffect(kind: kind, x: value),
          ),
          _EffectSlider(
            label: 'Dikey',
            value: y,
            min: 0,
            max: 1,
            onChanged: (value) =>
                controller.updateProceduralEffect(kind: kind, y: value),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => controller.resetProceduralEffect(kind),
              icon: const Icon(Icons.restart_alt),
              label: const Text('Sıfırla'),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => controller.renewProceduralVariation(kind),
              icon: const Icon(Icons.casino_outlined),
              label: const Text('Varyasyonu Yenile'),
            ),
          ),
        ],
      ],
    );
  }
}

class _EffectSlider extends StatelessWidget {
  const _EffectSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ayarı',
      value: value.toStringAsFixed(2),
      child: Row(
        children: [
          SizedBox(width: 82, child: Text(label)),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 46,
            child: Text(value.toStringAsFixed(1), textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _PresetsSection extends ConsumerWidget {
  const _PresetsSection({
    required this.photoPath,
    required this.projectId,
    required this.recipe,
    required this.onPresetSelected,
    required this.onStoredPresetSelected,
  });

  final String photoPath;
  final String projectId;
  final EditRecipe recipe;

  final ValueChanged<VintagePreset> onPresetSelected;
  final void Function(String presetId, EditRecipe recipe)
  onStoredPresetSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Preset> customPresets =
        ref
            .watch(customPresetsProvider)
            .asData
            ?.value
            .where((preset) => !preset.isBuiltIn)
            .toList() ??
        const <Preset>[];
    return SizedBox(
      height: 122,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: builtInVintagePresets.length + customPresets.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 10);
        },
        itemBuilder: (context, index) {
          if (index >= builtInVintagePresets.length) {
            final Preset preset =
                customPresets[index - builtInVintagePresets.length];
            final EditRecipe stored = EditRecipe.fromJsonString(
              preset.recipeJson,
            );
            return _StoredPresetCard(
              photoPath: photoPath,
              projectId: projectId,
              preset: preset,
              recipe: stored,
              isSelected: recipe.presetId == preset.id,
              onTap: () => onStoredPresetSelected(preset.id, stored),
            );
          }
          final VintagePreset preset = builtInVintagePresets[index];

          final bool isSelected = _isPresetSelected(
            preset: preset,
            recipe: recipe,
          );

          return _PresetCard(
            photoPath: photoPath,
            projectId: projectId,
            preset: preset,
            isSelected: isSelected,
            onTap: () {
              onPresetSelected(preset);
            },
          );
        },
      ),
    );
  }
}

class _StoredPresetCard extends StatelessWidget {
  const _StoredPresetCard({
    required this.photoPath,
    required this.projectId,
    required this.preset,
    required this.recipe,
    required this.isSelected,
    required this.onTap,
  });

  final String photoPath;
  final String projectId;
  final Preset preset;
  final EditRecipe recipe;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;
    return SizedBox(
      width: 92,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 82,
              height: 82,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoEffectLayer(
                      recipe: recipe,
                      grainSeed: createStableEffectSeed(
                        '$projectId:${preset.id}',
                      ),
                      child: Image.file(
                        File(photoPath),
                        fit: BoxFit.cover,
                        cacheWidth: 220,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Colors.black26),
                      ),
                    ),
                    if (isSelected)
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(Icons.check_circle, size: 22),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              preset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({
    required this.photoPath,
    required this.projectId,
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final String photoPath;
  final String projectId;
  final VintagePreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final EditRecipe previewRecipe = preset.applyTo(EditRecipe.initial());

    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      width: 92,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 82,
              height: 82,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: borderColor,
                  width: isSelected ? 3 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: PhotoEffectLayer(
                  recipe: previewRecipe,
                  grainSeed: createStableEffectSeed(
                    '$projectId:'
                    '${preset.id ?? 'original'}',
                  ),
                  child: Image.file(
                    File(photoPath),
                    fit: BoxFit.cover,
                    cacheWidth: 220,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) {
                      return ColoredBox(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        child: const Center(
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              preset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveStatusRow extends StatelessWidget {
  const _SaveStatusRow({required this.state});

  final EditorState state;

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final String text;
    late final Color color;

    if (state.saveError != null) {
      icon = Icons.error_outline;
      text = 'Kaydedilemedi';
      color = Theme.of(context).colorScheme.error;
    } else if (state.isSaving) {
      icon = Icons.sync;
      text = 'Kaydediliyor...';
      color = Theme.of(context).colorScheme.primary;
    } else if (state.hasUnsavedChanges) {
      icon = Icons.schedule;
      text = 'Değişiklikler bekliyor';
      color = Theme.of(context).colorScheme.secondary;
    } else if (state.lastSavedAt != null) {
      icon = Icons.cloud_done_outlined;
      text = 'Taslak kaydedildi';
      color = Theme.of(context).colorScheme.primary;
    } else {
      icon = Icons.check_circle_outline;
      text = 'Taslak güncel';
      color = Theme.of(context).colorScheme.outline;
    }

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.minimum,
    required this.maximum,
    required this.divisions,
    required this.showPlusSign,
    required this.onChanged,
    this.valueFormatter,
  });

  final String label;
  final IconData icon;
  final double value;
  final double minimum;
  final double maximum;
  final int divisions;
  final bool showPlusSign;

  final ValueChanged<double> onChanged;

  final String Function(double value)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final String displayedValue;

    if (valueFormatter != null) {
      displayedValue = valueFormatter!(value);
    } else {
      final int percentage = (value * 100).round();

      displayedValue = showPlusSign && percentage > 0
          ? '+$percentage'
          : '$percentage';
    }

    return Row(
      children: [
        SizedBox(
          width: 105,
          child: Row(
            children: [
              Icon(icon, size: 19),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(minimum, maximum).toDouble(),
            min: minimum,
            max: maximum,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 54,
          child: Text(
            displayedValue,
            maxLines: 1,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _EditorTool extends StatelessWidget {
  const _EditorTool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final Color foregroundColor = isActive
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : Theme.of(context).colorScheme.onSurface;

    final Color backgroundColor = isActive
        ? Theme.of(context).colorScheme.primaryContainer
        : Colors.transparent;

    return SizedBox(
      width: 76,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: foregroundColor),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isPresetSelected({
  required VintagePreset preset,
  required EditRecipe recipe,
}) {
  if (preset.id != null) {
    return recipe.presetId == preset.id;
  }

  return recipe.presetId == null &&
      recipe.brightness.abs() < 0.0001 &&
      recipe.contrast.abs() < 0.0001 &&
      recipe.saturation.abs() < 0.0001 &&
      recipe.warmth.abs() < 0.0001 &&
      recipe.fade.abs() < 0.0001 &&
      recipe.grainAmount.abs() < 0.0001 &&
      recipe.vignetteAmount.abs() < 0.0001;
}
