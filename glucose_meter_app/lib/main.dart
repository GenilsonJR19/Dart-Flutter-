import 'package:flutter/material.dart';

void main() {
  runApp(const GlucoseMeterApp());
}

class GlucoseMeterApp extends StatelessWidget {
  const GlucoseMeterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Glucose Meter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2A7F62),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const GlucoseHomePage(),
    );
  }
}

enum MealContext {
  fasting('Fasting'),
  beforeMeal('Before meal'),
  afterMeal('After meal'),
  bedtime('Bedtime');

  const MealContext(this.label);
  final String label;
}

class GlucoseLogEntry {
  GlucoseLogEntry({
    required this.id,
    required this.value,
    required this.mealContext,
    required this.loggedAt,
    required this.note,
  });

  final String id;
  final int value;
  final MealContext mealContext;
  final DateTime loggedAt;
  final String note;

  String get statusLabel {
    if (value < 70) {
      return 'Low';
    }
    if (value <= 140) {
      return 'In range';
    }
    return 'High';
  }

  Color statusColor(BuildContext context) {
    if (value < 70) {
      return Colors.orange.shade700;
    }
    if (value <= 140) {
      return Colors.green.shade700;
    }
    return Colors.red.shade700;
  }

  GlucoseLogEntry copyWith({
    int? value,
    MealContext? mealContext,
    DateTime? loggedAt,
    String? note,
  }) {
    return GlucoseLogEntry(
      id: id,
      value: value ?? this.value,
      mealContext: mealContext ?? this.mealContext,
      loggedAt: loggedAt ?? this.loggedAt,
      note: note ?? this.note,
    );
  }
}

class GlucoseHomePage extends StatefulWidget {
  const GlucoseHomePage({super.key});

  @override
  State<GlucoseHomePage> createState() => _GlucoseHomePageState();
}

class _GlucoseHomePageState extends State<GlucoseHomePage> {
  final List<GlucoseLogEntry> _entries = [
    GlucoseLogEntry(
      id: 'seed-1',
      value: 96,
      mealContext: MealContext.fasting,
      loggedAt: DateTime.now().subtract(const Duration(hours: 2)),
      note: 'Morning check',
    ),
    GlucoseLogEntry(
      id: 'seed-2',
      value: 148,
      mealContext: MealContext.afterMeal,
      loggedAt: DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      note: 'After lunch',
    ),
  ];

  Future<void> _openEntryForm([GlucoseLogEntry? entry]) async {
    final result = await showModalBottomSheet<GlucoseLogEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => EntryFormSheet(entry: entry),
    );

    if (result == null) {
      return;
    }

    setState(() {
      if (entry == null) {
        _entries.insert(0, result);
        return;
      }

      final index = _entries.indexWhere((item) => item.id == entry.id);
      if (index != -1) {
        _entries[index] = result;
      }
      _entries.sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    });
  }

  void _deleteEntry(String id) {
    setState(() {
      _entries.removeWhere((entry) => entry.id == id);
    });
  }

  double get _averageValue {
    if (_entries.isEmpty) {
      return 0;
    }
    final total = _entries.fold<int>(0, (sum, entry) => sum + entry.value);
    return total / _entries.length;
  }

  GlucoseLogEntry? get _latestEntry {
    if (_entries.isEmpty) {
      return null;
    }
    final sorted = [..._entries]..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    return sorted.first;
  }

  @override
  Widget build(BuildContext context) {
    final latest = _latestEntry;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Glucose Meter'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEntryForm,
        icon: const Icon(Icons.add),
        label: const Text('Log reading'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryCard(latest: latest),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Average',
                  value: '${_averageValue.toStringAsFixed(1)} mg/dL',
                  icon: Icons.monitor_heart_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Logs',
                  value: _entries.length.toString(),
                  icon: Icons.receipt_long_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Reading history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_entries.isEmpty)
            const _EmptyState()
          else
            ..._entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _LogCard(
                  entry: entry,
                  onEdit: () => _openEntryForm(entry),
                  onDelete: () => _deleteEntry(entry.id),
                ),
              ),
            ),
          const SizedBox(height: 88),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.latest});

  final GlucoseLogEntry? latest;

  @override
  Widget build(BuildContext context) {
    if (latest == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No readings yet', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text('Add your first glucose log to start tracking trends.'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Latest reading', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${latest!.value} mg/dL',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Chip(
                  label: Text(latest!.statusLabel),
                  avatar: Icon(
                    Icons.circle,
                    size: 12,
                    color: latest!.statusColor(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${latest!.mealContext.label} • ${_formatDateTime(latest!.loggedAt)}',
            ),
            if (latest!.note.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(latest!.note),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon),
            const SizedBox(height: 12),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final GlucoseLogEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${entry.value} mg/dL',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Chip(
                  label: Text(entry.statusLabel),
                  side: BorderSide(color: entry.statusColor(context)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${entry.mealContext.label} • ${_formatDateTime(entry.loggedAt)}'),
            if (entry.note.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(entry.note),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.monitor_heart_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Your glucose log is empty',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap "Log reading" to record your first measurement.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class EntryFormSheet extends StatefulWidget {
  const EntryFormSheet({super.key, this.entry});

  final GlucoseLogEntry? entry;

  @override
  State<EntryFormSheet> createState() => _EntryFormSheetState();
}

class _EntryFormSheetState extends State<EntryFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueController;
  late final TextEditingController _noteController;
  late MealContext _mealContext;
  late DateTime _loggedAt;

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(
      text: widget.entry?.value.toString() ?? '',
    );
    _noteController = TextEditingController(
      text: widget.entry?.note ?? '',
    );
    _mealContext = widget.entry?.mealContext ?? MealContext.fasting;
    _loggedAt = widget.entry?.loggedAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _loggedAt,
    );

    if (!mounted || selectedDate == null) {
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_loggedAt),
    );

    if (!mounted || selectedTime == null) {
      return;
    }

    setState(() {
      _loggedAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final value = int.parse(_valueController.text.trim());
    final entry = GlucoseLogEntry(
      id: widget.entry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      value: value,
      mealContext: _mealContext,
      loggedAt: _loggedAt,
      note: _noteController.text.trim(),
    );

    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 16),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.entry == null ? 'New reading' : 'Edit reading',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Glucose value',
                  suffixText: 'mg/dL',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = int.tryParse(value?.trim() ?? '');
                  if (parsed == null) {
                    return 'Enter a valid glucose value';
                  }
                  if (parsed < 20 || parsed > 600) {
                    return 'Value should be between 20 and 600';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MealContext>(
                initialValue: _mealContext,
                decoration: const InputDecoration(
                  labelText: 'Context',
                  border: OutlineInputBorder(),
                ),
                items: MealContext.values
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _mealContext = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDateTime,
                icon: const Icon(Icons.schedule),
                label: Text(_formatDateTime(_loggedAt)),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Optional details',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(widget.entry == null ? 'Save reading' : 'Update reading'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDateTime(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$month/$day/${value.year} $hour:$minute';
}
