import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const CountDownApp());
}

class CountDownApp extends StatelessWidget {
  const CountDownApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CountDown',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A90D9),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A90D9),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const CountDownHomePage(),
    );
  }
}

class CountDownHomePage extends StatefulWidget {
  const CountDownHomePage({super.key});

  @override
  State<CountDownHomePage> createState() => _CountDownHomePageState();
}

class _CountDownHomePageState extends State<CountDownHomePage> {
  DateTime? _targetDate;
  String _eventLabel = '';
  final TextEditingController _labelController = TextEditingController();

  static const String _prefKeyDate = 'target_date';
  static const String _prefKeyLabel = 'event_label';

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_prefKeyDate);
    final savedLabel = prefs.getString(_prefKeyLabel) ?? '';
    if (savedDate != null) {
      setState(() {
        _targetDate = DateTime.parse(savedDate);
        _eventLabel = savedLabel;
        _labelController.text = savedLabel;
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    if (_targetDate != null) {
      await prefs.setString(_prefKeyDate, _targetDate!.toIso8601String());
    }
    await prefs.setString(_prefKeyLabel, _eventLabel);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: DateTime(now.year + 20),
      helpText: 'Select countdown target date',
    );
    if (picked != null) {
      setState(() {
        _targetDate = DateTime(picked.year, picked.month, picked.day, 23, 59, 59);
      });
      await _saveData();
    }
  }

  void _onLabelChanged(String value) {
    setState(() => _eventLabel = value);
    _saveData();
  }

  int _daysRemaining() {
    if (_targetDate == null) return 0;
    final now = DateTime.now();
    final diff = _targetDate!.difference(DateTime(now.year, now.month, now.day));
    return diff.inDays;
  }

  bool _isArrived() {
    if (_targetDate == null) return false;
    return _daysRemaining() <= 0;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final days = _daysRemaining();
    final arrived = _isArrived();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        title: Text(
          'CountDown',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              // Event label field
              TextField(
                controller: _labelController,
                onChanged: _onLabelChanged,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Event name (optional)',
                  hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),

              const SizedBox(height: 32),

              // Countdown display
              if (_targetDate == null)
                _buildPromptCard(colorScheme)
              else if (arrived)
                _buildArrivedCard(colorScheme)
              else
                _buildCountdownCard(colorScheme, days),

              const SizedBox(height: 40),

              // Target date display
              if (_targetDate != null)
                Text(
                  DateFormat('EEEE, MMMM d, y').format(_targetDate!),
                  style: TextStyle(
                    fontSize: 15,
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.3,
                  ),
                ),

              const SizedBox(height: 32),

              // Pick date button
              FilledButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_rounded),
                label: Text(
                  _targetDate == null ? 'Choose a Date' : 'Change Date',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(220, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromptCard(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(Icons.hourglass_empty_rounded, size: 56, color: colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'No date selected',
            style: TextStyle(
              fontSize: 18,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap the button below to pick your target date.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownCard(ColorScheme colorScheme, int days) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            '$days',
            style: TextStyle(
              fontSize: 96,
              fontWeight: FontWeight.w800,
              color: colorScheme.onPrimaryContainer,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            days == 1 ? 'day to go' : 'days to go',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: colorScheme.onPrimaryContainer.withOpacity(0.8),
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrivedCard(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.tertiaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Icon(Icons.celebration_rounded, size: 64, color: colorScheme.tertiary),
          const SizedBox(height: 16),
          Text(
            _eventLabel.isNotEmpty ? 'It\'s here!' : 'The day is here!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: colorScheme.onTertiaryContainer,
            ),
          ),
          if (_eventLabel.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _eventLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: colorScheme.onTertiaryContainer.withOpacity(0.85),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'has arrived 🎉',
            style: TextStyle(
              fontSize: 18,
              color: colorScheme.onTertiaryContainer.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }
}
