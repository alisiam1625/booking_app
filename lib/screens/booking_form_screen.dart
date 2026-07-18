import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:uuid/uuid.dart';

import '../database/db_helper.dart';
import '../models/booking.dart';
import '../models/category.dart';
import '../utils/theme.dart';
import '../widgets/category_chip.dart';

class BookingFormScreen extends StatefulWidget {
  final Booking? booking;
  const BookingFormScreen({super.key, this.booking});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _countCtrl = TextEditingController(text: '1');

  BookingCategory _category = BookingCategory.restaurant;
  BookingStatus _status = BookingStatus.pending;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.booking;
    if (b != null) {
      _titleCtrl.text = b.title;
      _nameCtrl.text = b.customerName;
      _phoneCtrl.text = b.phone;
      _notesCtrl.text = b.notes;
      _priceCtrl.text = b.price == 0 ? '' : b.price.toString();
      _countCtrl.text = b.numberOfPeople.toString();
      _category = b.category;
      _status = b.status;
      _date = b.date;
      final parts = b.time.split(':');
      _time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    _priceCtrl.dispose();
    _countCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final timeStr =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final count = int.tryParse(_countCtrl.text) ?? 1;

    final booking = Booking(
      id: widget.booking?.id ?? const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      category: _category,
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      date: _date,
      time: timeStr,
      numberOfPeople: count,
      price: price,
      notes: _notesCtrl.text.trim(),
      status: _status,
      createdAt: widget.booking?.createdAt ?? DateTime.now(),
    );

    try {
      if (widget.booking == null) {
        await DBHelper.instance.insert(booking);
      } else {
        await DBHelper.instance.update(booking);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الحجز بنجاح'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في الحفظ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = intl.DateFormat('EEEE d MMMM y', 'ar').format(_date);
    final isEdit = widget.booking != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل الحجز' : 'حجز جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // الفئة
            const _Label('الفئة'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BookingCategory.all.map((c) {
                return CategoryChip(
                  category: c,
                  selected: _category == c,
                  onTap: () => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // العنوان
            const _Label('عنوان الحجز'),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'مثال: عشاء عائلي، غرفة مزدوجة...',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),

            // اسم العميل
            const _Label('اسم العميل'),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                hintText: 'الاسم الكامل',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),

            // رقم الجوال
            const _Label('رقم الجوال'),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: '05xxxxxxxx',
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'مطلوب';
                if (v.trim().length < 8) return 'رقم غير صالح';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // التاريخ والوقت
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('التاريخ'),
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(dateStr),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('الوقت'),
                      InkWell(
                        onTap: _pickTime,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.access_time),
                          ),
                          child: Text(_time.format(context)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // عدد الأشخاص والسعر
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('عدد الأشخاص'),
                      TextFormField(
                        controller: _countCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.group),
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 1) return 'رقم غير صالح';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('السعر (اختياري)'),
                      TextFormField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: '0.00',
                          prefixIcon: Icon(Icons.attach_money),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // الحالة
            const _Label('الحالة'),
            Wrap(
              spacing: 8,
              children: BookingStatus.values.map((s) {
                final selected = _status == s;
                return ChoiceChip(
                  label: Text(s.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _status = s),
                  selectedColor: AppTheme.primary.withValues(alpha: 0.2),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // ملاحظات
            const _Label('ملاحظات'),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'أي ملاحظات إضافية...',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 24),

            // زر الحفظ
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(isEdit ? 'حفظ التعديلات' : 'إنشاء الحجز'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, right: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
