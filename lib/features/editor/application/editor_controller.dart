import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/project_repository.dart';
import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../../../domain/models/vintage_preset.dart';
import '../domain/crop_ratio_option.dart';
import '../domain/date_stamp_style.dart';
import '../domain/light_leak_style.dart';
import '../domain/photo_frame_style.dart';
import '../domain/procedural_effect_style.dart';
import 'editor_state.dart';
import 'edit_history_state.dart';

final editorControllerProvider =
    NotifierProvider.family<EditorController, EditorState, EditorSession>(
      EditorController.new,
    );

class EditorController extends Notifier<EditorState> {
  EditorController(this.session);

  final EditorSession session;

  static const Duration _saveDebounce = Duration(milliseconds: 700);

  Timer? _saveTimer;
  EditRecipe? _transactionStart;

  @override
  EditorState build() {
    ref.onDispose(() {
      _saveTimer?.cancel();
    });

    EditRecipe recipe = EditRecipe.fromJsonString(session.initialRecipeJson);

    if (recipe.cropGeometryVersion < 1) {
      final double imageAspectRatio = resolveRotatedImageAspectRatio(
        imageWidth: session.photo.width,
        imageHeight: session.photo.height,
        rotationQuarterTurns: recipe.rotationQuarterTurns,
      );

      final Rect migratedRect = migrateLegacyCropRect(
        cropRatio: recipe.cropRatio,
        imageAspectRatio: imageAspectRatio,
        cropScale: recipe.cropScale,
        cropOffsetX: recipe.cropOffsetX,
        cropOffsetY: recipe.cropOffsetY,
      );

      recipe = recipe.copyWith(
        version: 3,
        cropGeometryVersion: 1,
        cropLeft: migratedRect.left,
        cropTop: migratedRect.top,
        cropRight: migratedRect.right,
        cropBottom: migratedRect.bottom,
      );
    }

    return EditorState(
      session: session,
      recipe: recipe,
      history: EditHistoryState.initial(recipe),
      isSaving: false,
      hasUnsavedChanges: false,
      isPositioningLight: false,
      isPositioningDate: false,
      isPositioningCrop: false,
      positioningEffect: null,
      saveError: null,
      lastSavedAt: null,
    );
  }

  void updateBrightness(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        brightness: value.clamp(-1.0, 1.0).toDouble(),
      ),
    );
  }

  void updateContrast(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        contrast: value.clamp(-1.0, 1.0).toDouble(),
      ),
    );
  }

  void updateSaturation(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        saturation: value.clamp(-1.0, 1.0).toDouble(),
      ),
    );
  }

  void updateWarmth(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        warmth: value.clamp(-1.0, 1.0).toDouble(),
      ),
    );
  }

  void updateFade(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        fade: value.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }

  void updateGrainAmount(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        grainAmount: value.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }

  void updateVignetteAmount(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        vignetteAmount: value.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }

  void applyPreset(VintagePreset preset) {
    _updateRecipe(preset.applyTo(state.recipe));
  }

  void applyStoredPreset(String presetId, EditRecipe stored) {
    final EditRecipe current = state.recipe;
    _updateRecipe(
      current.copyWith(
        presetId: presetId,
        brightness: stored.brightness,
        contrast: stored.contrast,
        saturation: stored.saturation,
        warmth: stored.warmth,
        fade: stored.fade,
        grainAmount: stored.grainAmount,
        vignetteAmount: stored.vignetteAmount,
        dustId: stored.dustId,
        dustOpacity: stored.dustOpacity,
        dustRotation: stored.dustRotation,
        dustScale: stored.dustScale,
        dustOffsetX: stored.dustOffsetX,
        dustOffsetY: stored.dustOffsetY,
        dustVariation: stored.dustVariation,
        scratchId: stored.scratchId,
        scratchOpacity: stored.scratchOpacity,
        scratchRotation: stored.scratchRotation,
        scratchScale: stored.scratchScale,
        scratchOffsetX: stored.scratchOffsetX,
        scratchOffsetY: stored.scratchOffsetY,
        scratchVariation: stored.scratchVariation,
        lightLeakId: stored.lightLeakId,
        lightLeakOpacity: stored.lightLeakOpacity,
        lightLeakRotation: stored.lightLeakRotation,
        lightLeakScale: stored.lightLeakScale,
        lightLeakOffsetX: stored.lightLeakOffsetX,
        lightLeakOffsetY: stored.lightLeakOffsetY,
        sunRayId: stored.sunRayId,
        sunRayOpacity: stored.sunRayOpacity,
        sunRayRotation: stored.sunRayRotation,
        sunRayScale: stored.sunRayScale,
        sunRayOffsetX: stored.sunRayOffsetX,
        sunRayOffsetY: stored.sunRayOffsetY,
        sunRayVariation: stored.sunRayVariation,
        frameId: stored.frameId,
        frameOpacity: stored.frameOpacity,
      ),
    );
  }

  void selectLightLeak(LightLeakStyle? style) {
    if (style == null) {
      state = state.copyWith(isPositioningLight: false);

      _updateRecipe(
        state.recipe.copyWith(
          lightLeakId: null,
          lightLeakOpacity: 0,
          lightLeakRotation: 0,
          lightLeakScale: 1,
          lightLeakOffsetX: 0.5,
          lightLeakOffsetY: 0.5,
        ),
      );

      return;
    }

    _updateRecipe(
      state.recipe.copyWith(
        lightLeakId: style.id,
        lightLeakOpacity: style.defaultOpacity,
        lightLeakRotation: style.defaultRotation,
        lightLeakScale: style.defaultScale,
        lightLeakOffsetX: style.defaultOffsetX,
        lightLeakOffsetY: style.defaultOffsetY,
      ),
    );
  }

  void updateLightLeakOpacity(double value) {
    _updateRecipe(
      state.recipe.copyWith(lightLeakOpacity: value.clamp(0.0, 1.0).toDouble()),
    );
  }

  void updateLightLeakScale(double value) {
    _updateRecipe(
      state.recipe.copyWith(lightLeakScale: value.clamp(0.5, 2.5).toDouble()),
    );
  }

  void updateLightLeakRotation(double value) {
    _updateRecipe(
      state.recipe.copyWith(
        lightLeakRotation: value.clamp(-180.0, 180.0).toDouble(),
      ),
    );
  }

  void updateLightLeakOffsetX(double value) {
    _updateRecipe(
      state.recipe.copyWith(lightLeakOffsetX: value.clamp(0.0, 1.0).toDouble()),
    );
  }

  void updateLightLeakOffsetY(double value) {
    _updateRecipe(
      state.recipe.copyWith(lightLeakOffsetY: value.clamp(0.0, 1.0).toDouble()),
    );
  }

  void updateLightLeakPosition({required double x, required double y}) {
    _updateRecipe(
      state.recipe.copyWith(
        lightLeakOffsetX: x.clamp(0.0, 1.0).toDouble(),
        lightLeakOffsetY: y.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }

  void setLightPositioning(bool enabled) {
    final bool canEnable = enabled && state.recipe.lightLeakId != null;

    state = state.copyWith(
      isPositioningLight: canEnable,
      isPositioningDate: canEnable ? false : state.isPositioningDate,
      isPositioningCrop: canEnable ? false : state.isPositioningCrop,
      clearPositioningEffect: canEnable,
    );
  }

  void resetLightLeak() {
    state = state.copyWith(isPositioningLight: false);

    _updateRecipe(
      state.recipe.copyWith(
        lightLeakId: null,
        lightLeakOpacity: 0,
        lightLeakRotation: 0,
        lightLeakScale: 1,
        lightLeakOffsetX: 0.5,
        lightLeakOffsetY: 0.5,
      ),
    );
  }

  void setDateEnabled(bool enabled) {
    if (!enabled) {
      state = state.copyWith(isPositioningDate: false);

      _updateRecipe(state.recipe.copyWith(dateEnabled: false));

      return;
    }

    final String currentText = state.recipe.dateText.trim();

    _updateRecipe(
      state.recipe.copyWith(
        dateEnabled: true,
        dateText: currentText.isEmpty
            ? formatAnalogDateTime(
                DateTime.now(),
                includeTime: state.recipe.dateIncludeTime,
              )
            : state.recipe.dateText,
      ),
    );
  }

  void useTodayDate() {
    _updateRecipe(
      state.recipe.copyWith(
        dateEnabled: true,
        dateText: formatAnalogDateTime(
          DateTime.now(),
          includeTime: state.recipe.dateIncludeTime,
        ),
      ),
    );
  }

  void setDateIncludeTime(bool enabled) {
    _updateRecipe(
      state.recipe.copyWith(
        dateIncludeTime: enabled,
        dateEnabled: true,
        dateText: formatAnalogDateTime(DateTime.now(), includeTime: enabled),
      ),
    );
  }

  void updateDateText(String value) {
    final String normalized = normalizeDateStampText(value);

    _updateRecipe(
      state.recipe.copyWith(dateEnabled: true, dateText: normalized),
    );
  }

  void selectDateStyle(DateStampStyle style) {
    _updateRecipe(
      state.recipe.copyWith(dateEnabled: true, dateStyleId: style.id),
    );
  }

  void updateDatePosition({required double x, required double y}) {
    _updateRecipe(
      state.recipe.copyWith(
        datePositionX: x.clamp(0.0, 1.0).toDouble(),
        datePositionY: y.clamp(0.0, 1.0).toDouble(),
      ),
    );
  }

  void setDatePositioning(bool enabled) {
    final bool canEnable =
        enabled &&
        state.recipe.dateEnabled &&
        state.recipe.dateText.trim().isNotEmpty;

    state = state.copyWith(
      isPositioningDate: canEnable,
      isPositioningLight: canEnable ? false : state.isPositioningLight,
      isPositioningCrop: canEnable ? false : state.isPositioningCrop,
      clearPositioningEffect: canEnable,
    );
  }

  void resetDateStamp() {
    final EditRecipe defaults = EditRecipe.initial();

    state = state.copyWith(isPositioningDate: false);

    _updateRecipe(
      state.recipe.copyWith(
        dateEnabled: false,
        dateText: '',
        dateStyleId: defaults.dateStyleId,
        datePositionX: defaults.datePositionX,
        datePositionY: defaults.datePositionY,
        dateIncludeTime: false,
      ),
    );
  }

  void selectPhotoFrame(PhotoFrameStyle? style) {
    if (style == null) {
      _updateRecipe(state.recipe.copyWith(frameId: null, frameOpacity: 0));

      return;
    }

    _updateRecipe(
      state.recipe.copyWith(
        frameId: style.id,
        frameOpacity: style.defaultOpacity,
      ),
    );
  }

  void updateFrameOpacity(double value) {
    if (state.recipe.frameId == null) {
      return;
    }

    _updateRecipe(
      state.recipe.copyWith(frameOpacity: value.clamp(0.0, 1.0).toDouble()),
    );
  }

  void resetPhotoFrame() {
    _updateRecipe(state.recipe.copyWith(frameId: null, frameOpacity: 0));
  }

  void selectCropRatio(String ratioId) {
    final CropRatioOption option = findCropRatioOption(ratioId);

    final Rect currentRect = _currentCropRect();

    final Rect nextRect = option.id == 'free'
        ? currentRect
        : createCenteredCropRect(
            cropRatio: option.id,
            imageAspectRatio: _currentImageAspectRatio(),
          );

    _updateRecipe(
      state.recipe.copyWith(
        cropRatio: option.id,
        cropGeometryVersion: 1,
        cropLeft: nextRect.left,
        cropTop: nextRect.top,
        cropRight: nextRect.right,
        cropBottom: nextRect.bottom,
        cropScale: 1,
        cropOffsetX: 0,
        cropOffsetY: 0,
      ),
    );
  }

  void updateCropRect(Rect rect) {
    final Rect safeRect = sanitizeNormalizedCropRect(rect);

    _updateRecipe(
      state.recipe.copyWith(
        cropGeometryVersion: 1,
        cropLeft: safeRect.left,
        cropTop: safeRect.top,
        cropRight: safeRect.right,
        cropBottom: safeRect.bottom,
        cropScale: 1,
        cropOffsetX: 0,
        cropOffsetY: 0,
      ),
    );
  }

  void rotateCropLeft() {
    _rotateCropTo(normalizeQuarterTurns(state.recipe.rotationQuarterTurns - 1));
  }

  void rotateCropRight() {
    _rotateCropTo(normalizeQuarterTurns(state.recipe.rotationQuarterTurns + 1));
  }

  void _rotateCropTo(int quarterTurns) {
    final int safeTurns = normalizeQuarterTurns(quarterTurns);

    final double imageAspectRatio = _currentImageAspectRatio(
      rotationQuarterTurns: safeTurns,
    );

    final Rect nextRect = createCenteredCropRect(
      cropRatio: state.recipe.cropRatio,
      imageAspectRatio: imageAspectRatio,
    );

    _updateRecipe(
      state.recipe.copyWith(
        rotationQuarterTurns: safeTurns,
        cropGeometryVersion: 1,
        cropLeft: nextRect.left,
        cropTop: nextRect.top,
        cropRight: nextRect.right,
        cropBottom: nextRect.bottom,
        cropScale: 1,
        cropOffsetX: 0,
        cropOffsetY: 0,
      ),
    );
  }

  void setCropPositioning(bool enabled) {
    state = state.copyWith(
      isPositioningCrop: enabled,
      isPositioningLight: enabled ? false : state.isPositioningLight,
      isPositioningDate: enabled ? false : state.isPositioningDate,
      clearPositioningEffect: enabled,
    );
  }

  void closeActiveMode() {
    state = state.copyWith(
      isPositioningLight: false,
      isPositioningDate: false,
      isPositioningCrop: false,
      clearPositioningEffect: true,
    );
  }

  void setProceduralPositioning(ProceduralEffectKind kind, bool enabled) {
    state = state.copyWith(
      isPositioningLight: false,
      isPositioningDate: false,
      isPositioningCrop: false,
      positioningEffect: enabled ? kind : null,
      clearPositioningEffect: !enabled,
    );
  }

  void resetCropAndRotation() {
    state = state.copyWith(isPositioningCrop: false);

    _updateRecipe(
      state.recipe.copyWith(
        cropRatio: 'original',
        cropGeometryVersion: 1,
        cropLeft: 0,
        cropTop: 0,
        cropRight: 1,
        cropBottom: 1,
        cropScale: 1,
        cropOffsetX: 0,
        cropOffsetY: 0,
        rotationQuarterTurns: 0,
      ),
    );
  }

  Rect _currentCropRect() {
    return sanitizeNormalizedCropRect(
      Rect.fromLTRB(
        state.recipe.cropLeft,
        state.recipe.cropTop,
        state.recipe.cropRight,
        state.recipe.cropBottom,
      ),
    );
  }

  double _currentImageAspectRatio({int? rotationQuarterTurns}) {
    return resolveRotatedImageAspectRatio(
      imageWidth: session.photo.width,
      imageHeight: session.photo.height,
      rotationQuarterTurns:
          rotationQuarterTurns ?? state.recipe.rotationQuarterTurns,
    );
  }

  void resetColorAdjustments() {
    _updateRecipe(
      state.recipe.copyWith(
        presetId: null,
        brightness: 0,
        contrast: 0,
        saturation: 0,
        warmth: 0,
        fade: 0,
      ),
    );
  }

  void resetFilmEffects() {
    _updateRecipe(
      state.recipe.copyWith(presetId: null, grainAmount: 0, vignetteAmount: 0),
    );
  }

  void selectProceduralEffect(
    ProceduralEffectStyle? style,
    ProceduralEffectKind kind,
  ) {
    if (style == null) {
      resetProceduralEffect(kind);
      return;
    }
    switch (kind) {
      case ProceduralEffectKind.dust:
        _updateRecipe(
          state.recipe.copyWith(
            dustId: style.id,
            dustOpacity: style.defaultOpacity,
            dustScale: style.defaultScale,
            dustRotation: style.defaultRotation,
            dustOffsetX: style.defaultX,
            dustOffsetY: style.defaultY,
          ),
        );
      case ProceduralEffectKind.scratch:
        _updateRecipe(
          state.recipe.copyWith(
            scratchId: style.id,
            scratchOpacity: style.defaultOpacity,
            scratchScale: style.defaultScale,
            scratchRotation: style.defaultRotation,
            scratchOffsetX: style.defaultX,
            scratchOffsetY: style.defaultY,
          ),
        );
      case ProceduralEffectKind.sunRay:
        _updateRecipe(
          state.recipe.copyWith(
            sunRayId: style.id,
            sunRayOpacity: style.defaultOpacity,
            sunRayScale: style.defaultScale,
            sunRayRotation: style.defaultRotation,
            sunRayOffsetX: style.defaultX,
            sunRayOffsetY: style.defaultY,
          ),
        );
    }
  }

  void updateProceduralEffect({
    required ProceduralEffectKind kind,
    double? opacity,
    double? scale,
    double? rotation,
    double? x,
    double? y,
  }) {
    switch (kind) {
      case ProceduralEffectKind.dust:
        _updateRecipe(
          state.recipe.copyWith(
            dustOpacity: opacity,
            dustScale: scale,
            dustRotation: rotation,
            dustOffsetX: x,
            dustOffsetY: y,
          ),
        );
      case ProceduralEffectKind.scratch:
        _updateRecipe(
          state.recipe.copyWith(
            scratchOpacity: opacity,
            scratchScale: scale,
            scratchRotation: rotation,
            scratchOffsetX: x,
            scratchOffsetY: y,
          ),
        );
      case ProceduralEffectKind.sunRay:
        _updateRecipe(
          state.recipe.copyWith(
            sunRayOpacity: opacity,
            sunRayScale: scale,
            sunRayRotation: rotation,
            sunRayOffsetX: x,
            sunRayOffsetY: y,
          ),
        );
    }
  }

  void resetProceduralEffect(ProceduralEffectKind kind) {
    if (state.positioningEffect == kind) {
      state = state.copyWith(clearPositioningEffect: true);
    }
    switch (kind) {
      case ProceduralEffectKind.dust:
        _updateRecipe(
          state.recipe.copyWith(
            dustId: null,
            dustOpacity: 0,
            dustRotation: 0,
            dustScale: 1,
            dustOffsetX: .5,
            dustOffsetY: .5,
          ),
        );
      case ProceduralEffectKind.scratch:
        _updateRecipe(
          state.recipe.copyWith(
            scratchId: null,
            scratchOpacity: 0,
            scratchRotation: 0,
            scratchScale: 1,
            scratchOffsetX: .5,
            scratchOffsetY: .5,
          ),
        );
      case ProceduralEffectKind.sunRay:
        _updateRecipe(
          state.recipe.copyWith(
            sunRayId: null,
            sunRayOpacity: 0,
            sunRayRotation: 0,
            sunRayScale: 1,
            sunRayOffsetX: .5,
            sunRayOffsetY: .5,
          ),
        );
    }
  }

  void renewProceduralVariation(ProceduralEffectKind kind) {
    switch (kind) {
      case ProceduralEffectKind.dust:
        _updateRecipe(
          state.recipe.copyWith(
            dustVariation: (state.recipe.dustVariation + 1) % 1000000,
          ),
        );
      case ProceduralEffectKind.scratch:
        _updateRecipe(
          state.recipe.copyWith(
            scratchVariation: (state.recipe.scratchVariation + 1) % 1000000,
          ),
        );
      case ProceduralEffectKind.sunRay:
        _updateRecipe(
          state.recipe.copyWith(
            sunRayVariation: (state.recipe.sunRayVariation + 1) % 1000000,
          ),
        );
    }
  }

  void _updateRecipe(EditRecipe recipe) {
    final EditHistoryState history = _transactionStart == null
        ? state.history.commit(recipe)
        : state.history.replaceCurrent(recipe);
    state = state.copyWith(
      recipe: history.current,
      history: history,
      hasUnsavedChanges: true,
      isSaving: false,
      saveError: null,
    );

    _scheduleSave();
  }

  void beginEditTransaction() {
    _transactionStart ??= state.recipe;
  }

  void commitEditTransaction() {
    final EditRecipe? start = _transactionStart;
    if (start == null) return;
    final EditRecipe current = state.recipe;
    _transactionStart = null;
    final EditHistoryState history = state.history
        .replaceCurrent(start)
        .commit(current);
    state = state.copyWith(recipe: history.current, history: history);
    _scheduleSave();
  }

  void cancelEditTransaction() {
    final EditRecipe? start = _transactionStart;
    if (start == null) return;
    _transactionStart = null;
    state = state.copyWith(
      recipe: start,
      history: state.history.replaceCurrent(start),
    );
  }

  void undo() {
    final EditHistoryState history = state.history.undo();
    if (identical(history, state.history)) return;
    _restoreHistory(history);
  }

  void redo() {
    final EditHistoryState history = state.history.redo();
    if (identical(history, state.history)) return;
    _restoreHistory(history);
  }

  void resetAll() {
    _updateRecipe(EditRecipe.initial());
  }

  void _restoreHistory(EditHistoryState history) {
    state = state.copyWith(
      recipe: history.current,
      history: history,
      hasUnsavedChanges: true,
      isPositioningLight: false,
      isPositioningDate: false,
      isPositioningCrop: false,
      saveError: null,
    );
    _scheduleSave();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();

    _saveTimer = Timer(_saveDebounce, () {
      unawaited(saveNow());
    });
  }

  Future<void> saveNow() async {
    _saveTimer?.cancel();

    if (!state.hasUnsavedChanges || state.isSaving) {
      return;
    }

    final String recipeJson = state.recipe.toJsonString();

    final String projectId = state.session.photo.projectId;

    state = state.copyWith(isSaving: true, saveError: null);

    try {
      await ref
          .read(projectRepositoryProvider)
          .saveRecipe(projectId: projectId, recipeJson: recipeJson);

      final bool recipeChangedDuringSave =
          state.recipe.toJsonString() != recipeJson;

      state = state.copyWith(
        isSaving: false,
        hasUnsavedChanges: recipeChangedDuringSave,
        saveError: null,
        lastSavedAt: DateTime.now(),
      );

      if (recipeChangedDuringSave) {
        _scheduleSave();
      }
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        hasUnsavedChanges: true,
        saveError: error.toString(),
      );
    }
  }
}
