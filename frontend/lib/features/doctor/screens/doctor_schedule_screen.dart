import 'package:flutter/material.dart';

import '../models/doctor_schedule_model.dart';
import '../services/doctor_schedule_service.dart';

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  int _timeToMinutes(String time) {
    final parts = time.split(':');

    final hours = int.parse(parts[0]);
    final minutes = int.parse(parts[1]);

    return (hours * 60) + minutes;
  }

  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final Map<int, List<WorkingPeriod>> _periods = {
    for (int day = 1; day <= 7; day++) day: [],
  };

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isGenerating = false;
  String _timezone = 'Asia/Kolkata';

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    try {
      final schedule = await DoctorScheduleService.getSchedule();

      if (!mounted) return;

      if (schedule != null) {
        setState(() {
          _timezone = schedule.timezone;

          for (final period in schedule.weeklySchedule) {
            _periods[period.dayOfWeek]!.add(period);
          }
        });
      }
    } catch (error) {
      if (!mounted) return;
      _showMessage('Unable to load your schedule.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: isError
            ? Colors.red.shade700
            : const Color(0xFF287B52),
      ),
    );
  }

  void _addPeriod(int day) {
    setState(() {
      _periods[day]!.add(
        const WorkingPeriod(dayOfWeek: 1, startTime: '09:00', endTime: '12:00'),
      );

      final lastIndex = _periods[day]!.length - 1;

      _periods[day]![lastIndex] = WorkingPeriod(
        dayOfWeek: day,
        startTime: '09:00',
        endTime: '12:00',
      );
    });
  }

  void _removePeriod(int day, int index) {
    setState(() {
      _periods[day]!.removeAt(index);
    });
  }

  Future<void> _selectTime(int day, int index, bool isStart) async {
    final period = _periods[day]![index];
    final currentTime = isStart ? period.startTime : period.endTime;

    final parts = currentTime.split(':');

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );

    if (selectedTime == null || !mounted) return;

    final formattedTime =
        '${selectedTime.hour.toString().padLeft(2, '0')}:'
        '${selectedTime.minute.toString().padLeft(2, '0')}';

    setState(() {
      _periods[day]![index] = WorkingPeriod(
        dayOfWeek: day,
        startTime: isStart ? formattedTime : period.startTime,
        endTime: isStart ? period.endTime : formattedTime,
      );
    });
  }

  Future<void> _saveSchedule() async {
    final schedulePeriods = <WorkingPeriod>[];

    for (final day in _days.asMap().entries) {
      final dayNumber = day.key + 1;
      final periods = _periods[dayNumber]!;

      for (final period in periods) {
        if (_timeToMinutes(period.startTime) >=
            _timeToMinutes(period.endTime)) {
          _showMessage(
            '${day.value}: End time must be after start time.',
            isError: true,
          );
          return;
        }

        schedulePeriods.add(period);
      }
    }

    if (schedulePeriods.isEmpty) {
      _showMessage('Please select at least one working period.', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final schedule = DoctorScheduleModel(
        weeklySchedule: schedulePeriods,
        timezone: _timezone,
      );

      await DoctorScheduleService.saveSchedule(schedule);

      if (!mounted) return;

      _showMessage('Weekly schedule saved successfully.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        'Unable to save schedule. Please check your details.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _generateAvailability() async {
    setState(() => _isGenerating = true);

    try {
      final result = await DoctorScheduleService.generateAvailability();

      if (!mounted) return;

      final generatedCount = result['generatedCount'];

      _showMessage(
        generatedCount == null
            ? 'Availability generated successfully.'
            : '$generatedCount appointment slots generated.',
      );
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Unable to generate availability. Save your schedule first.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  Widget _buildTimeButton(String label, String value, VoidCallback onPressed) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF1565C0),
          side: const BorderSide(color: Color(0xFFD5E5F8)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCard(int dayNumber) {
    final periods = _periods[dayNumber]!;
    final isActive = periods.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? const Color(0xFFBDD7F5) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFFE5F0FF)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.calendar_today_rounded,
                  color: isActive
                      ? const Color(0xFF1565C0)
                      : const Color(0xFF94A3B8),
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _days[dayNumber - 1],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF152238),
                  ),
                ),
              ),
              Switch(
                value: isActive,
                activeThumbColor: const Color(0xFF1565C0),
                onChanged: (enabled) {
                  setState(() {
                    if (!enabled) {
                      _periods[dayNumber]!.clear();
                    } else {
                      _addPeriod(dayNumber);
                    }
                  });
                },
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 12),
            for (int index = 0; index < periods.length; index++) ...[
              Row(
                children: [
                  _buildTimeButton(
                    'Start time',
                    periods[index].startTime,
                    () => _selectTime(dayNumber, index, true),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Color(0xFF94A3B8),
                      size: 18,
                    ),
                  ),
                  _buildTimeButton(
                    'End time',
                    periods[index].endTime,
                    () => _selectTime(dayNumber, index, false),
                  ),
                  IconButton(
                    tooltip: 'Remove period',
                    onPressed: () => _removePeriod(dayNumber, index),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
              if (index < periods.length - 1) const SizedBox(height: 10),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _addPeriod(dayNumber),
                icon: const Icon(Icons.add_rounded, size: 19),
                label: const Text('Add another time period'),
              ),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.only(left: 50),
              child: Text(
                'Day off',
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        title: const Text(
          'My Schedule',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(18),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5F0FF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Set your working hours',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF16365C),
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'Choose your working days and configure '
                                'one or more time periods for each day.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF49698D),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: const [
                                  Icon(
                                    Icons.public_rounded,
                                    color: Color(0xFF1565C0),
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Timezone: Asia/Kolkata',
                                    style: TextStyle(
                                      color: Color(0xFF315B91),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Weekly availability',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF152238),
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (int day = 1; day <= 7; day++) _buildDayCard(day),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving || _isGenerating
                                ? null
                                : _saveSchedule,
                            icon: _isSaving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded),
                            label: Text(
                              _isSaving ? 'Saving...' : 'Save Schedule',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: _isSaving || _isGenerating
                                ? null
                                : _generateAvailability,
                            icon: _isGenerating
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.event_available_rounded),
                            label: Text(
                              _isGenerating
                                  ? 'Generating...'
                                  : 'Generate Appointment Slots',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF1565C0),
                              side: const BorderSide(color: Color(0xFF1565C0)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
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
