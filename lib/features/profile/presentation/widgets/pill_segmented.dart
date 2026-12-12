import 'package:flutter/material.dart';

class PillOption<T> {
  const PillOption(this.value, this.label);
  final T value;
  final String label;
}

class PillSegmented<T> extends StatelessWidget {
  const PillSegmented({
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerHighest,
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option.value == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(option.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 46,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: option.value == selected
                          ? scheme.primary
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      option.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: option.value == selected
                            ? scheme.onPrimary
                            : scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
