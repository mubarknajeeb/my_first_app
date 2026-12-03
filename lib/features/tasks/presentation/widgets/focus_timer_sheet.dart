import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/task.dart';

/// Built-in Pomodoro focus timer modal linked to a specific task.
class FocusTimerSheet extends StatefulWidget {
  final Task task;
  final int initialMinutes;
  final VoidCallback onCompleteTask;
  final ValueChanged<int>? onFocusSessionCompleted;

  const FocusTimerSheet({
    super.key,
    required this.task,
    this.initialMinutes = 25,
    required this.onCompleteTask,
    this.onFocusSessionCompleted,
  });

  @override
  State<FocusTimerSheet> createState() => _FocusTimerSheetState();
}

class _FocusTimerSheetState extends State<FocusTimerSheet> {
  static const List<({String label, int minutes})> _presets = [
    (label: 'تركيز عميق 45 د', minutes: 45),
    (label: 'تركيز 25 د', minutes: 25),
    (label: 'تركيز سريع 15 د', minutes: 15),
    (label: 'استراحة 5 د', minutes: 5),
  ];

  late int _totalSeconds;
  late int _remainingSeconds;
  bool _isRunning = false;
  bool _sessionRecorded = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final mins = widget.initialMinutes > 0 ? widget.initialMinutes : 25;
    _totalSeconds = mins * 60;
    _remainingSeconds = _totalSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectPreset(int minutes) {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _sessionRecorded = false;
      _totalSeconds = minutes * 60;
      _remainingSeconds = minutes * 60;
    });
  }

  void _toggleRunning() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    if (_remainingSeconds == 0) {
      _remainingSeconds = _totalSeconds;
      _sessionRecorded = false;
    }
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
        _recordSessionIfNeeded();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _recordSessionIfNeeded() {
    if (_sessionRecorded) return;
    _sessionRecorded = true;
    final mins = (_totalSeconds / 60).round();
    widget.onFocusSessionCompleted?.call(mins > 0 ? mins : 1);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _sessionRecorded = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  String _formattedCountdown() {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor = isDark ? AppColors.textDark : AppColors.textLight;
    final primary = Theme.of(context).colorScheme.primary;
    final progress =
        _totalSeconds == 0 ? 0.0 : _remainingSeconds / _totalSeconds;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(102),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'مؤقت التركيز ⏱️',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor.withAlpha(160),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _presets.map((preset) {
                    final selected = _totalSeconds == preset.minutes * 60;
                    return ChoiceChip(
                      label: Text(
                        preset.label,
                        style: TextStyle(
                          color: selected ? Colors.white : null,
                          fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      selected: selected,
                      selectedColor: primary,
                      onSelected: (_) => _selectPreset(preset.minutes),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          backgroundColor: primary.withAlpha(38),
                          valueColor: AlwaysStoppedAnimation<Color>(primary),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formattedCountdown(),
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          Text(
                            _remainingSeconds == 0
                                ? 'انتهى الوقت!'
                                : (_isRunning ? 'جاري التركيز...' : 'جاهز'),
                            style: TextStyle(
                              fontSize: 12,
                              color: primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _toggleRunning,
                      icon: Icon(
                        _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                      label: Text(_isRunning ? 'إيقاف مؤقت' : 'ابدأ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('إعادة'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onCompleteTask();
                    },
                    icon: const Icon(Icons.check_circle_outline_rounded,
                        color: AppColors.priorityLow),
                    label: const Text(
                      'إتمام المهمة الآن',
                      style: TextStyle(
                        color: AppColors.priorityLow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
