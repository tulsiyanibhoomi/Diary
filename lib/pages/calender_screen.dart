import 'package:animations/animations.dart';
import 'package:diary/pages/diary_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../components/diary_entry_card.dart';
import '../database/database_functions.dart';
import '../utils/passcode.dart';
import 'lock_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  final Map<DateTime, List<DiaryEntry>> _entriesByDate = {};
  bool _isLoading = true;

  final List<String> _months = List.generate(12, (i) => DateFormat.MMMM().format(DateTime(0, i + 1)));
  final List<int> _years = List.generate(5, (i) => DateTime.now().year -5 + i);

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  final dao = DiaryDao();

  Future<void> _loadEntries() async {
    setState(() {
      _isLoading = true;
    });
    final grouped = await dao.getEntriesByDate();
    setState(() {
      _entriesByDate.clear();
      _entriesByDate.addAll(grouped);
      _isLoading = false;
    });
  }

  List<DiaryEntry> _getEntriesForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _entriesByDate[date] ?? [];
  }

  void _unlockAndOpenDiary(BuildContext context, DiaryEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LockScreen(
          type: PasscodeType.diary,
          onUnlocked: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => DiaryPage(id: entry.id!),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showMonthYearPicker() async {
    int selectedMonth = _focusedDay.month;
    int selectedYear = _focusedDay.year;

    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              const SizedBox(height: 16),
              const Text(
                'Select Month & Year',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Year picker
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 50,
                        perspective: 0.005,
                        diameterRatio: 1.2,
                        onSelectedItemChanged: (index) {
                          selectedYear = _years[index];
                        },
                        physics: const FixedExtentScrollPhysics(),
                        childDelegate: ListWheelChildBuilderDelegate(
                          childCount: _years.length,
                          builder: (context, index) {
                            final year = _years[index];
                            return Center(
                              child: Text(
                                year.toString(),
                                style: const TextStyle(fontSize: 18),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Month picker
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 50,
                        perspective: 0.005,
                        diameterRatio: 1.2,
                        onSelectedItemChanged: (index) {
                          selectedMonth = index + 1;
                        },
                        physics: const FixedExtentScrollPhysics(),
                        childDelegate: ListWheelChildBuilderDelegate(
                          childCount: 12,
                          builder: (context, index) {
                            return Center(
                              child: Text(
                                _months[index],
                                style: const TextStyle(fontSize: 18),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context, DateTime(selectedYear, selectedMonth));
                      },
                      child: const Text("OK"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _focusedDay = picked;
        _selectedDay = picked;
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    final entries =
        _selectedDay != null ? _getEntriesForDay(_selectedDay!) : [];

    return SafeArea(
      child: Column(
        children: [
          GestureDetector(
            onTap: _showMonthYearPicker,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(1.0)),
                child: TableCalendar(
                  firstDay: DateTime.utc(2022, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: CalendarFormat.month,
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },
                  eventLoader: (day) {
                    final entries = _getEntriesForDay(day);
                    return entries.isNotEmpty ? [entries.first] : [];
                  },
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  calendarStyle: CalendarStyle(
                    selectedDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _isLoading
              ? CircularProgressIndicator()
              : Expanded(
                  child: entries.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              "No entries for this day 📝",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return DiaryEntryCard(
                              entry: entry,
                              showDate: false,
                              heroOnEmoji: false,
                              onTap: entry.isLocked == 1
                                  ? () => _unlockAndOpenDiary(context, entry)
                                  : null,
                            );
                          },
                        ),
                ),
        ],
      ),
    );
  }
}
