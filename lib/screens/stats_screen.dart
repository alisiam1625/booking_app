import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../database/db_helper.dart';
import '../models/booking.dart';
import '../models/category.dart';
import '../utils/theme.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, int> _byCategory = {};
  int _total = 0;
  int _upcoming = 0;
  double _totalRevenue = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final byCat = await DBHelper.instance.getStatsByCategory();
    final all = await DBHelper.instance.getAll();
    final now = DateTime.now();
    final upcoming =
        all.where((b) => b.date.isAfter(now)).length;
    final revenue = all
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (sum, b) => sum + b.price);

    if (!mounted) return;
    setState(() {
      _byCategory = byCat;
      _total = all.length;
      _upcoming = upcoming;
      _totalRevenue = revenue;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final today = intl.DateFormat('EEEE d MMMM y', 'ar')
        .format(DateTime.now());

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            today,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),

          // بطاقات الأرقام الرئيسية
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.event_note,
                  label: 'إجمالي الحجوزات',
                  value: '$_total',
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.upcoming,
                  label: 'القادمة',
                  value: '$_upcoming',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatCard(
            icon: Icons.attach_money,
            label: 'إجمالي الإيرادات',
            value: '${_totalRevenue.toStringAsFixed(2)} ر.س',
            color: Colors.green,
            wide: true,
          ),
          const SizedBox(height: 24),

          const Text(
            'توزيع الحجوزات حسب الفئة',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _byCategory.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'لا توجد بيانات بعد',
                          style:
                              TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  : Column(
                      children: BookingCategory.all.map((c) {
                        final count = _byCategory[c.id] ?? 0;
                        final pct = _total == 0
                            ? 0.0
                            : count / _total;
                        return _CategoryBar(
                          category: c,
                          count: count,
                          percentage: pct,
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool wide;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: wide ? double.infinity : null,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.02)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final BookingCategory category;
  final int count;
  final double percentage;

  const _CategoryBar({
    required this.category,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(category.icon, color: category.color, size: 18),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                '$count (${(percentage * 100).toStringAsFixed(0)}%)',
                style: TextStyle(
                  color: category.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(category.color),
            ),
          ),
        ],
      ),
    );
  }
}
