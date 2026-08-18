import 'package:flutter/material.dart';

import '../state/editor_state.dart';

class TimestampEditor extends StatelessWidget {
  final EditorState state;

  const TimestampEditor({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.selectedLineIndex < 0 ||
        state.project == null ||
        state.selectedLineIndex >= state.project!.lines.length) {
      return const SizedBox.shrink();
    }

    final line = state.project!.lines[state.selectedLineIndex];

    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timestamp Editor',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Current: ${line.formattedTimestamp}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAdjustmentButton(
                  context,
                  '-1.0s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(seconds: -1),
                  ),
                ),
                _buildAdjustmentButton(
                  context,
                  '-0.1s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(milliseconds: -100),
                  ),
                ),
                _buildAdjustmentButton(
                  context,
                  '-0.01s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(milliseconds: -10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAdjustmentButton(
                  context,
                  '+0.01s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(milliseconds: 10),
                  ),
                ),
                _buildAdjustmentButton(
                  context,
                  '+0.1s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(milliseconds: 100),
                  ),
                ),
                _buildAdjustmentButton(
                  context,
                  '+1.0s',
                  () => state.adjustTimestamp(
                    state.selectedLineIndex,
                    const Duration(seconds: 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'Global Offset',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAdjustmentButton(
                  context,
                  'Global -1s',
                  () => state.applyGlobalOffset(const Duration(seconds: -1)),
                ),
                _buildAdjustmentButton(
                  context,
                  'Global +1s',
                  () => state.applyGlobalOffset(const Duration(seconds: 1)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdjustmentButton(
    BuildContext context,
    String label,
    VoidCallback onPressed,
  ) {
    return ElevatedButton(onPressed: onPressed, child: Text(label));
  }
}
