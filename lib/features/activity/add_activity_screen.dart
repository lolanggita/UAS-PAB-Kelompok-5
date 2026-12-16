import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../data/models/activity.dart';
import '../../data/models/emission_factor.dart';
import '../../providers/activity_provider.dart';
import '../../providers/emission_provider.dart';

/// Layar Tambah Aktivitas (FR-03, FR-04, FR-05) milik Anggota 1.
/// Pratinjau emisi memakai EmissionService milik Anggota 3.
/// Jika [initial] diisi, layar berfungsi sebagai form ubah aktivitas (FR-06).
class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key, this.initial});

  final Activity? initial;

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  String _category = ActivityCategory.transportasi;
  String? _type;
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final a = widget.initial;
    if (a != null) {
      _category = a.category;
      _type = a.type;
      _date = a.date;
      _amount.text = Fmt.plain(a.amount);
      _note.text = a.note;
    }
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _unit => ActivityCategory.unit(_category);

  /// Emisi pratinjau; null bila input belum valid.
  double? _preview(EmissionProvider emission) {
    final type = _type;
    if (type == null) return null;
    if (Validators.amount(_amount.text, _unit) != null) return null;
    return emission.hitung(type, Validators.parseNumber(_amount.text)!);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      helpText: 'Tanggal aktivitas',
    );
    if (picked != null) {
      setState(() {
        _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final emission = context.read<EmissionProvider>();
    final activities = context.read<ActivityProvider>();
    final type = _type!;
    final amount = Validators.parseNumber(_amount.text)!;
    final kg = emission.hitung(type, amount);

    final activity = Activity(
      id: widget.initial?.id ?? '',
      category: _category,
      type: type,
      amount: amount,
      unit: _unit,
      emissionKg: kg,
      date: _date,
      note: _note.text.trim(),
    );

    setState(() => _saving = true);
    String? error;
    error = _isEdit
        ? await activities.update(activity)
        : await activities.add(activity);
    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      showSnack(context, error, error: true);
      return;
    }
    showSnack(
      context,
      '${_isEdit ? 'Aktivitas diperbarui' : 'Aktivitas tersimpan'}: ${Fmt.kg(kg)}',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final emission = context.watch<EmissionProvider>();
    final factors = emission.service.factorsOf(_category);
    if (_type == null || !factors.any((f) => f.type == _type)) {
      _type = factors.isNotEmpty ? factors.first.type : null;
    }
    final factor = _type == null ? null : emission.service.factorOf(_type!);
    final preview = _preview(emission);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Aktivitas' : 'Tambah Aktivitas'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Kategori', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: ActivityCategory.transportasi,
                  icon: Icon(Icons.directions_bus),
                  label: Text('Transportasi'),
                ),
                ButtonSegment(
                  value: ActivityCategory.listrik,
                  icon: Icon(Icons.bolt),
                  label: Text('Listrik'),
                ),
                ButtonSegment(
                  value: ActivityCategory.makanan,
                  icon: Icon(Icons.restaurant),
                  label: Text('Makanan'),
                ),
              ],
              selected: {_category},
              showSelectedIcon: false,
              onSelectionChanged: _isEdit
                  ? null
                  : (s) => setState(() {
                        _category = s.first;
                        _type = null;
                      }),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              key: ValueKey(_category),
              initialValue: _type,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: _typeLabel(_category),
                prefixIcon: Icon(_categoryIcon(_category)),
              ),
              items: [
                for (final f in factors)
                  DropdownMenuItem(value: f.type, child: Text(f.label)),
              ],
              onChanged: (v) => setState(() => _type = v),
              validator: (v) => v == null ? 'Pilih jenis aktivitas' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: _amountLabel(_category),
                suffixText: _unit,
                helperText: _amountHelper(_category),
                prefixIcon: const Icon(Icons.straighten),
              ),
              validator: (v) => Validators.amount(v, _unit),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Tanggal'),
              subtitle: Text(Fmt.dayLong(_date)),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickDate,
            ),
            TextFormField(
              controller: _note,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 8),
            _PreviewCard(category: _category, kg: preview, factor: factor),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Aktivitas'),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _categoryIcon(String c) => switch (c) {
        ActivityCategory.transportasi => Icons.directions_bus,
        ActivityCategory.listrik => Icons.bolt,
        _ => Icons.restaurant,
      };

  static String _typeLabel(String c) => switch (c) {
        ActivityCategory.transportasi => 'Moda transportasi',
        ActivityCategory.listrik => 'Sumber listrik',
        _ => 'Jenis makanan',
      };

  static String _amountLabel(String c) => switch (c) {
        ActivityCategory.transportasi => 'Jarak tempuh',
        ActivityCategory.listrik => 'Pemakaian listrik',
        _ => 'Jumlah porsi',
      };

  static String _amountHelper(String c) => switch (c) {
        ActivityCategory.transportasi => 'Total jarak perjalanan dalam kilometer',
        ActivityCategory.listrik =>
          'Lihat selisih angka meteran atau kWh token yang terpakai',
        _ => '1 porsi ≈ 100 g (lihat keterangan jenis makanan)',
      };
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.category,
    required this.kg,
    required this.factor,
  });

  final String category;
  final double? kg;
  final EmissionFactor? factor;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.categoryColor(category);
    final f = factor;
    return Card(
      color: color.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pratinjau emisi',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              kg == null ? '-' : Fmt.kg(kg!),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (f != null) ...[
              const SizedBox(height: 8),
              Text(
                'Faktor emisi: ${Fmt.number(f.value)} kg CO₂e per ${f.unit}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Sumber: ${f.source}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
