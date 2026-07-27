import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/project_repository.dart';
import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../../../domain/models/vintage_preset.dart';
import '../domain/light_leak_style.dart';
import 'editor_state.dart';

final editorControllerProvider =
    NotifierProvider.family<EditorController, EditorState, EditorSession>(
      EditorController.new,
    );

class EditorController extends Notifier<EditorState> {
  EditorController(this.session);

  final EditorSession session;

  static const Duration _saveDebounce = Duration(milliseconds: 700);

  Timer? _saveTimer;

  @override
  EditorState build() {
    ref.onDispose(() {
      _saveTimer?.cancel();
    });

    return EditorState(
      session: session,
      recipe: EditRecipe.fromJsonString(session.initialRecipeJson),
      isSaving: false,
      hasUnsavedChanges: false,
      isPositioningLight: false,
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

    state = state.copyWith(isPositioningLight: canEnable);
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

  void _updateRecipe(EditRecipe recipe) {
    state = state.copyWith(
      recipe: recipe,
      hasUnsavedChanges: true,
      isSaving: false,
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
