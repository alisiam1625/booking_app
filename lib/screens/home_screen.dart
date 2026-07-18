import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/booking.dart';
import '../models/category.dart';
import '../utils/theme.dart';
import '../widgets/booking_card.dart';
import '../widgets/category_chip.dart';
import 'booking_details_screen.dart';
import 'booking_form_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  BookingCategory? _selectedCategory;
  String _searchQuery = '';
  List<Booking> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _loading = true);
    final bookings =
        await DBHelper.instance.getAll(categoryFilter: _selectedCategory);
    setState(() {
      _bookings = bookings;
      _loading = false;
    });
  }

  List<Booking> get _filteredBookings {
    if (_searchQuery.isEmpty) return _bookings;
    final q = _searchQuery.toLowerCase();
    return _bookings.where((b) {
      return b.title.toLowerCase().contains(q) ||
          b.customerName.toLowerCase().contains(q) ||
          b.phone.contains(q) ||
          b.notes.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openForm({Booking? booking}) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BookingFormScreen(booking: booking),
      ),
    );
    if (result == true) _loadBookings();
  }

  Future<void> _openDetails(Booking booking) async {
    final result =
        await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => BookingDetailsScreen(bookingId: booking.id),
    ));
    if (result == true) _loadBookings();
  }

  Future<void> _deleteBooking(Booking booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الحجز'),
        content: Text('هل تريد حذف "${booking.title}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await DBHelper.instance.delete(booking.id);
      _loadBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildBookingsList(),
      const StatsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحجوزات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'الإحصائيات',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const StatsScreen(),
              ));
            },
          ),
        ],
      ),
      body: pages[_currentTab],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('حجز جديد'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'الحجوزات',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics),
            label: 'الإحصائيات',
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsList() {
    return Column(
      children: [
        // شريط البحث
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'بحث عن حجز...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),

        // فلاتر الفئات
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              // شيب "الكل"
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedCategory = null);
                    _loadBookings();
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _selectedCategory == null
                          ? AppTheme.primary.withValues(alpha: 0.15)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedCategory == null
                            ? AppTheme.primary
                            : Colors.grey.shade300,
                        width:
                            _selectedCategory == null ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.apps,
                          size: 18,
                          color: _selectedCategory == null
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'الكل',
                          style: TextStyle(
                            color: _selectedCategory == null
                                ? AppTheme.primary
                                : AppTheme.textPrimary,
                            fontWeight: _selectedCategory == null
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ...BookingCategory.all.map(
                (c) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: CategoryChip(
                    category: c,
                    selected: _selectedCategory == c,
                    onTap: () {
                      setState(() => _selectedCategory = c);
                      _loadBookings();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // قائمة الحجوزات
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _filteredBookings.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _loadBookings,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: _filteredBookings.length,
                        itemBuilder: (ctx, i) {
                          final b = _filteredBookings[i];
                          return BookingCard(
                            booking: b,
                            onTap: () => _openDetails(b),
                            onDelete: () => _deleteBooking(b),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_busy,
              size: 80, color: AppTheme.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          const Text(
            'لا توجد حجوزات',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'اضغط على "حجز جديد" لإضافة أول حجز',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
