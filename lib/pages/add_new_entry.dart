import 'dart:async';
import 'package:diary/pages/set_passcode.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sentiment_dart/sentiment_dart.dart';
import '../database/database_functions.dart';
import '../utils/moods.dart';
import '../utils/passcode.dart';
import 'home.dart';

class AddNewEntry extends StatefulWidget {

  final int? id;

  const AddNewEntry({
    Key? key,
    this.id,
  }) : super(key: key);


  @override
  State<AddNewEntry> createState() => _AddNewEntryState();
}

class _AddNewEntryState extends State<AddNewEntry> {

  bool _isMoodManuallySelected = false;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _selectedMood = '😊';
  String _selectedLabel = 'Happy';
  Timer? _debounce;
  bool _isLocked = false;
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _contentFocusNode = FocusNode();


  @override
  void initState() {
    super.initState();
    _contentController.addListener(_onContentChanged);

    if(widget.id!=null){
      _loadEntryById(widget.id!);
    }
  }

  Future<void> _loadEntryById(int id) async {
    final dao = DiaryDao();
    final entry = await dao.getEntryById(id);

    if (entry != null) {
      setState(() {
        _titleController.text = entry.title;
        _contentController.text = entry.content;
        _selectedMood = entry.emoji;
        _selectedLabel = entry.label;
        _selectedDate = DateTime.parse(entry.date);
        _isMoodManuallySelected = true;
        _isLocked = entry.isLocked == 1;
      });
    }
  }

  void _onContentChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(seconds: 1), () {
      final content = _contentController.text.trim();

      if (content.isNotEmpty && !_isMoodManuallySelected) {
        final result = Sentiment.analysis(content, emoji: true);
        final score = result.score;

        setState(() {
          _selectedMood = mapScoreToMood(score as int);
        });
      }
    });
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Entry'),
        actions: [
          IconButton(
            icon: Icon(_isLocked ? Icons.lock : Icons.lock_open),
            tooltip: _isLocked ? 'Entry Locked' : 'Tap to Lock Entry',
            onPressed: () async {
              if (_isLocked) {
                setState(() => _isLocked = false);
              } else {
                _titleFocusNode.unfocus();
                _contentFocusNode.unfocus();
                FocusScope.of(context).unfocus();
                await Future.delayed(Duration(milliseconds: 100));
                final hasPasscode = await hasDiaryPasscode();
                if (!hasPasscode) {
                  final shouldSet = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: Theme.of(context).dialogBackgroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Text(
                        "Set Diary Passcode",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 20,
                        ),
                      ),
                      content: Text(
                        "To lock this entry, you must set a Diary Entry Passcode.\n\nDo you want to set it now?",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
                      actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(
                            "Cancel",
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text("Set Passcode"),
                        ),
                      ],
                    ),
                  );

                  if (shouldSet == true) {
                    final success = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SetPasscodeScreen(type: PasscodeType.diary),
                      ),
                    );

                    if (success == true) {
                      setState(() => _isLocked = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Entry locked and saved')),
                      );
                      await Future.delayed(Duration(milliseconds: 500));
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const Home()),
                            (route) => false,
                      );
                    }
                  }
                } else {
                  setState(() => _isLocked = true);
                }
              }
            },
          ),
        ],
      ),
      body:Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF3E5F5), Color(0xFFFFF3E0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    Text(
                      "How are you feeling today?",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 50,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: moods.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final mood = moods[index];
                          final isSelected = _selectedMood == mood['emoji'];
                          final moodColor = getMoodColor(mood['label']!);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedMood = mood['emoji']!;
                                _selectedLabel = mood['label']!;
                                _isMoodManuallySelected = true;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? moodColor : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected ? moodColor : Colors.grey.shade300,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(mood['emoji']!, style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 6),
                                  Text(
                                    mood['label']!,
                                    style: GoogleFonts.openSans(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${DateFormat.yMMMd().format(_selectedDate)}",
                          style: GoogleFonts.openSans(fontSize: 16),
                        ),
                        TextButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today),
                          label: Text(
                            "Change Date",
                            style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _titleController,
                      focusNode: _titleFocusNode,
                      style: GoogleFonts.robotoSlab(fontSize: 20),
                      decoration: InputDecoration(
                        labelText: 'Title',
                        labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title, color: Theme.of(context).colorScheme.primary),
                      ),
                      validator: (value) =>
                      value == null || value.isEmpty ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: 150,
                        maxHeight: MediaQuery.of(context).size.height * 0.4,
                      ),
                      child: TextFormField(
                        autofocus: false,
                        focusNode: _contentFocusNode,
                        controller: _contentController,
                        style: GoogleFonts.openSans(fontSize: 16),
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          labelText: 'Content',
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                          border: const OutlineInputBorder(),
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: const EdgeInsets.only(bottom: 160),
                            child: Icon(Icons.edit_note, color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                        validator: (value) =>
                        value == null || value.isEmpty ? 'Enter some content' : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final newEntry = DiaryEntry(
                      id: widget.id,
                      title: _titleController.text,
                      content: _contentController.text,
                      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
                      emoji: _selectedMood,
                      label: _selectedLabel,
                      isLocked: _isLocked ? 1 : 0,
                    );

                    final dao = DiaryDao();

                    if(widget.id!=null){
                      await dao.updateEntry(newEntry);
                      Navigator.pop(context, true);
                    }
                    else {
                      await dao.insertEntry(newEntry);
                      Navigator.pop(context, true);
                    }
                  },
                  label: Text(
                    'Save Entry',
                    style: GoogleFonts.openSans(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}