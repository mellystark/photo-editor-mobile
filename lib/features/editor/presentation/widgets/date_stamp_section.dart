import 'package:flutter/material.dart';

import '../../../../domain/models/edit_recipe.dart';
import '../../domain/date_stamp_style.dart';

class DateStampSection extends StatefulWidget {
  const DateStampSection({
    required this.recipe,
    required this.isPositioning,
    required this.onEnabledChanged,
    required this.onUseToday,
    required this.onIncludeTimeChanged,
    required this.onTextChanged,
    required this.onStyleSelected,
    required this.onPositioningChanged,
    required this.onReset,
    super.key,
  });

  final EditRecipe recipe;
  final bool isPositioning;

  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onUseToday;
  final ValueChanged<bool> onIncludeTimeChanged;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<DateStampStyle> onStyleSelected;
  final ValueChanged<bool> onPositioningChanged;
  final VoidCallback onReset;

  @override
  State<DateStampSection> createState() => _DateStampSectionState();
}

class _DateStampSectionState extends State<DateStampSection> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();

    _textController = TextEditingController(text: widget.recipe.dateText);

    _focusNode = FocusNode();
  }

  @override
  void didUpdateWidget(covariant DateStampSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.recipe.dateText != widget.recipe.dateText &&
        !_focusNode.hasFocus &&
        _textController.text != widget.recipe.dateText) {
      _textController.value = TextEditingValue(
        text: widget.recipe.dateText,
        selection: TextSelection.collapsed(
          offset: widget.recipe.dateText.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.recipe.dateEnabled;

    return Column(
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Tarih damgası',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            enabled
                ? 'Tarih fotoğrafın üzerinde gösteriliyor.'
                : 'Fotoğrafa analog kamera tarihi ekle.',
          ),
          value: enabled,
          onChanged: widget.onEnabledChanged,
        ),
        if (enabled) ...[
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Saati göster'),
            subtitle: const Text('Tarih damgasına saat ve dakika ekler.'),
            value: widget.recipe.dateIncludeTime,
            onChanged: widget.onIncludeTimeChanged,
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  focusNode: _focusNode,
                  maxLength: 24,
                  maxLines: 1,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Tarih veya metin',
                    hintText: "27 07 '26",
                    counterText: '',
                    prefixIcon: Icon(Icons.edit_calendar_outlined),
                  ),
                  onChanged: widget.onTextChanged,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Bugünün tarihini kullan',
                onPressed: () {
                  _focusNode.unfocus();
                  widget.onUseToday();
                },
                icon: const Icon(Icons.today_outlined),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Stil',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 105,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: builtInDateStampStyles.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 10);
              },
              itemBuilder: (context, index) {
                final DateStampStyle style = builtInDateStampStyles[index];

                return _DateStampStyleCard(
                  style: style,
                  isSelected: widget.recipe.dateStyleId == style.id,
                  onTap: () {
                    widget.onStyleSelected(style);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: widget.recipe.dateText.trim().isEmpty
                      ? null
                      : () {
                          _focusNode.unfocus();

                          widget.onPositioningChanged(!widget.isPositioning);
                        },
                  icon: Icon(
                    widget.isPositioning
                        ? Icons.check
                        : Icons.touch_app_outlined,
                  ),
                  label: Text(
                    widget.isPositioning
                        ? 'Konumu tamamla'
                        : 'Fotoğraf üzerinde taşı',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Tarih damgasını kaldır',
                onPressed: () {
                  _focusNode.unfocus();
                  widget.onReset();
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DateStampStyleCard extends StatelessWidget {
  const _DateStampStyleCard({
    required this.style,
    required this.isSelected,
    required this.onTap,
  });

  final DateStampStyle style;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isSelected
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      width: 104,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 96,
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
                child: ColoredBox(
                  color: const Color(0xFF333333),
                  child: Center(
                    child: Transform.rotate(
                      angle: style.rotationDegrees * 0.017453292519943295,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: style.horizontalPadding * 0.55,
                          vertical: style.verticalPadding * 0.55,
                        ),
                        decoration: style.createDecoration(),
                        child: Text(
                          "27 07 '26",
                          maxLines: 1,
                          style: style.createTextStyle(11),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              style.name,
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
