import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/edit_recipe.dart';
import '../../../domain/models/editor_session.dart';
import '../../settings/application/settings_store.dart';
import '../application/export_service.dart';
import '../domain/export_models.dart';
import '../../../data/repositories/project_repository.dart';

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({
    required this.session,
    required this.recipe,
    this.service = const ExportService(),
    super.key,
  });

  final EditorSession session;
  final EditRecipe recipe;
  final ExportService service;

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  ExportService get _service => widget.service;
  ExportQuality _quality = ExportQuality.high;
  ExportFormat _format = ExportFormat.jpeg;
  ExportState _state = const ExportState();
  ExportCancellationToken? _cancellationToken;
  bool _preserveCaptureDate = true;
  bool _removeLocationMetadata = true;

  @override
  void initState() {
    super.initState();
    _loadDefaults();
  }

  Future<void> _loadDefaults() async {
    const SettingsStore store = SettingsStore();
    final (
      ExportQuality quality,
      ExportFormat format,
      bool preserveCaptureDate,
      bool removeLocationMetadata,
    ) = await (
      store.quality(),
      store.format(),
      store.preserveCaptureDate(),
      store.removeLocationMetadata(),
    ).wait;
    if (!mounted || _isBusy) return;
    setState(() {
      _quality = quality;
      _format = format;
      _preserveCaptureDate = preserveCaptureDate;
      _removeLocationMetadata = removeLocationMetadata;
    });
  }

  bool get _isBusy =>
      _state.stage != ExportStage.idle &&
      _state.stage != ExportStage.completed &&
      _state.stage != ExportStage.failed;

  Future<void> _export() async {
    setState(() {
      _state = const ExportState(stage: ExportStage.preparing);
    });
    try {
      _cancellationToken = ExportCancellationToken();
      final ExportResult result = await _service.renderAndSave(
        originalPath: widget.session.photo.originalPath,
        projectId: widget.session.photo.projectId,
        recipe: widget.recipe,
        options: ExportOptions(
          quality: _quality,
          format: _format,
          preserveCaptureDate: _preserveCaptureDate,
          removeLocationMetadata: _removeLocationMetadata,
        ),
        onStateChanged: (state) {
          if (mounted) setState(() => _state = state);
        },
        cancellationToken: _cancellationToken,
      );
      await ref
          .read(projectRepositoryProvider)
          .recordExport(
            projectId: widget.session.photo.projectId,
            path: result.galleryUri ?? result.filePath,
            format: result.format.label,
            width: result.width,
            height: result.height,
          );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ExportResultPage(result: result, service: _service),
        ),
      );
    } on ExportException catch (error) {
      if (!mounted) return;
      setState(() {
        _state = ExportState(
          stage: ExportStage.failed,
          errorMessage: error.message,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dışa Aktar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Kalite', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ExportQuality>(
              segments: ExportQuality.values
                  .map(
                    (quality) => ButtonSegment<ExportQuality>(
                      value: quality,
                      label: Text(quality.label),
                    ),
                  )
                  .toList(),
              selected: <ExportQuality>{_quality},
              onSelectionChanged: _isBusy
                  ? null
                  : (selection) => setState(() => _quality = selection.first),
            ),
            const SizedBox(height: 24),
            Text('Format', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ExportFormat>(
              segments: ExportFormat.values
                  .map(
                    (format) => ButtonSegment<ExportFormat>(
                      value: format,
                      label: Text(format.label),
                    ),
                  )
                  .toList(),
              selected: <ExportFormat>{_format},
              onSelectionChanged: _isBusy
                  ? null
                  : (selection) => setState(() => _format = selection.first),
            ),
            const SizedBox(height: 28),
            if (_isBusy) ...[
              LinearProgressIndicator(value: _state.progress),
              const SizedBox(height: 12),
              Text(
                _stageLabel(_state.stage),
                textAlign: TextAlign.center,
                semanticsLabel:
                    'Dışa aktarma durumu: ${_stageLabel(_state.stage)}',
              ),
            ],
            if (_state.errorMessage != null) ...[
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_state.errorMessage!),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _service.openAppSettings,
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Uygulama Ayarlarını Aç'),
              ),
            ],
            FilledButton.icon(
              onPressed: _isBusy ? null : _export,
              icon: const Icon(Icons.save_alt),
              label: Text(
                _state.stage == ExportStage.failed ? 'Tekrar Dene' : 'Kaydet',
              ),
            ),
            if (_isBusy)
              TextButton(
                onPressed: () {
                  _cancellationToken?.cancel();
                  setState(() {
                    _state = const ExportState(
                      stage: ExportStage.failed,
                      errorMessage: 'Dışa aktarma iptal ediliyor…',
                    );
                  });
                },
                child: const Text('İptal'),
              ),
          ],
        ),
      ),
    );
  }
}

class ExportResultPage extends StatelessWidget {
  const ExportResultPage({
    required this.result,
    required this.service,
    super.key,
  });

  final ExportResult result;
  final ExportService service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Fotoğraf kaydedildi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.check_circle, size: 72),
            const SizedBox(height: 16),
            Text(
              'Fotoğraf kaydedildi',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            Text(result.displayName, textAlign: TextAlign.center),
            Text(
              '${result.format.label} • ${result.width} × ${result.height}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => service.openGallery(result),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galeride Aç'),
            ),
            OutlinedButton.icon(
              onPressed: () => service.share(result),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Paylaş'),
            ),
            OutlinedButton(
              onPressed: () => context.goNamed('home'),
              child: const Text('Yeni Fotoğraf Düzenle'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Projeye Dön'),
            ),
          ],
        ),
      ),
    );
  }
}

String _stageLabel(ExportStage stage) {
  return switch (stage) {
    ExportStage.preparing => 'Fotoğraf hazırlanıyor…',
    ExportStage.rendering => 'Efektler uygulanıyor…',
    ExportStage.encoding => 'Dosya kodlanıyor…',
    ExportStage.saving => 'Galeriye kaydediliyor…',
    ExportStage.completed => 'Tamamlandı',
    ExportStage.failed => 'Dışa aktarma başarısız',
    ExportStage.idle => 'Hazır',
  };
}
