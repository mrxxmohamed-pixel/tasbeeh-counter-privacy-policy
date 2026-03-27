import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tasbeeh_state.dart';
import '../services/tasbeeh_storage.dart';

class TasbeehCounterPage extends StatefulWidget {
  const TasbeehCounterPage({
    super.key,
    this.storage = const TasbeehStorage(),
    this.enableHaptics = true,
  });

  final TasbeehStorage storage;
  final bool enableHaptics;

  @override
  State<TasbeehCounterPage> createState() => _TasbeehCounterPageState();
}

class _TasbeehCounterPageState extends State<TasbeehCounterPage> {
  TasbeehState _state = TasbeehState.initial();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final savedState = await widget.storage.load();
    if (!mounted) {
      return;
    }

    setState(() {
      _state = savedState;
      _isLoading = false;
    });
  }

  Future<void> _saveState(TasbeehState nextState) async {
    setState(() {
      _state = nextState;
    });
    await widget.storage.save(nextState);
  }

  Future<void> _incrementCounter() async {
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }

    await _saveState(_state.incrementSelected());
  }

  Future<void> _resetCounter() async {
    if (_state.selectedEntry.count == 0) {
      return;
    }

    await _saveState(_state.resetSelected());
  }

  Future<void> _selectPhrase(String id) async {
    if (id == _state.selectedId) {
      return;
    }

    await _saveState(_state.selectPhrase(id));
  }

  Future<void> _showAddPhraseDialog() async {
    var draftPhrase = '';
    final phrase = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة تسبيح'),
          content: TextField(
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'مثال: لا إله إلا الله',
            ),
            onChanged: (value) {
              draftPhrase = value;
            },
            onSubmitted: (value) {
              Navigator.of(context).pop(value.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(draftPhrase.trim()),
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    );

    if (phrase == null || phrase.trim().isEmpty) {
      return;
    }

    await _saveState(_state.addPhrase(phrase));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentEntry = _state.selectedEntry;

    return Scaffold(
      appBar: AppBar(title: const Text('المسبحة الإلكترونية')),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x11000000),
                                  blurRadius: 24,
                                  offset: Offset(0, 14),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'التسبيح الحالي',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .primary
                                                      .withValues(alpha: 0.72),
                                                ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            currentEntry.phrase,
                                            style: theme.textTheme.headlineSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(
                                                    0xFF21352C,
                                                  ),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton.tonalIcon(
                                      key: const Key('addPhraseButton'),
                                      onPressed: _showAddPhraseDialog,
                                      icon: const Icon(Icons.add),
                                      label: const Text('إضافة'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _state.entries.map((entry) {
                                    return ChoiceChip(
                                      label: Text(entry.phrase),
                                      selected: entry.id == _state.selectedId,
                                      showCheckmark: false,
                                      onSelected: (_) =>
                                          _selectPhrase(entry.id),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'العدد الحالي',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.72,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${currentEntry.count}',
                            key: const Key('countText'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontSize: 88,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF21352C),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Align(
                            child: OutlinedButton.icon(
                              key: const Key('resetButton'),
                              onPressed: currentEntry.count == 0
                                  ? null
                                  : _resetCounter,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('تصفير العداد'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                side: BorderSide(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            key: const Key('incrementButton'),
                            onPressed: _incrementCounter,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(170),
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(34),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.touch_app_rounded, size: 44),
                                const SizedBox(height: 12),
                                Text(
                                  'اضغط للتسبيح',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'يزيد العداد ضغطة واحدة كل مرة',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.86),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'يتم حفظ كل تسبيح وعدّاده محليًا على الجهاز.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF54635B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
