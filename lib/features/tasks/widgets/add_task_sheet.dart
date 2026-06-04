import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';

class AddTaskSheet extends StatefulWidget {
  const AddTaskSheet({super.key});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedPriority = 'Orta';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _hasAlarm = false;
  bool _addToCalendar = false;
  bool _showCalendar = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        // Tarih ve saati birleştir
        DateTime? finalDueDate;
        if (_selectedDate != null) {
          if (_selectedTime != null) {
            finalDueDate = DateTime(
              _selectedDate!.year,
              _selectedDate!.month,
              _selectedDate!.day,
              _selectedTime!.hour,
              _selectedTime!.minute,
            );
          } else {
            finalDueDate = _selectedDate;
          }
        }

        context.read<TaskBloc>().add(
          TaskCreateRequested(
            userId: authState.user.id,
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            priority: _selectedPriority,
            dueDate: finalDueDate,
            hasAlarm: _hasAlarm,
            addToCalendar: _addToCalendar,
            location: _locationController.text.trim().isEmpty
                ? null
                : _locationController.text.trim(),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Yeni Görev',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Görev Başlığı'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Başlık gerekli' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Açıklama'),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              _buildPrioritySelector(),
              const SizedBox(height: 16),
              _buildDateSelector(),
              if (_showCalendar) _buildCalendar(),
              if (_selectedDate != null) ...[
                const SizedBox(height: 8),
                _buildTimeSelector(),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Konum (opsiyonel)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                child: SwitchListTile(
                  value: _hasAlarm && _selectedTime != null,
                  onChanged: _selectedTime != null
                      ? (v) => setState(() => _hasAlarm = v)
                      : null,
                  title: const Text('Alarm Kur'),
                  subtitle: Text(
                    _selectedTime != null
                        ? '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')} - 1 saat önce hatırlatır'
                        : 'Alarm için önce saat seçin',
                    style: TextStyle(
                      fontSize: 12,
                      color: _selectedTime != null
                          ? Colors.grey[500]
                          : Colors.orange[400],
                    ),
                  ),
                  secondary: Icon(
                    Icons.alarm,
                    color: _selectedTime != null
                        ? AppTheme.primaryColor
                        : Colors.grey[400],
                  ),
                  activeColor: AppTheme.primaryColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Material(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                child: SwitchListTile(
                  value: _addToCalendar,
                  onChanged: (v) => setState(() => _addToCalendar = v),
                  title: const Text('Takvime Ekle'),
                  subtitle: Text(
                    _selectedTime != null
                        ? 'Saat ${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')} olarak eklenecek'
                        : 'Saat seçilmezse 09:00 olarak eklenir',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  secondary: const Icon(
                    Icons.event,
                    color: AppTheme.primaryColor,
                  ),
                  activeColor: AppTheme.primaryColor,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Görev Ekle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Öncelik',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: AppConstants.taskPriorities.map((p) {
            final selected = _selectedPriority == p;
            final color = AppTheme.getPriorityColor(p);
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedPriority = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? color : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      p,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : color,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: () => setState(() => _showCalendar = !_showCalendar),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_outlined),
            const SizedBox(width: 12),
            Text(
              _selectedDate == null
                  ? 'Tarih Seç (opsiyonel)'
                  : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              style: TextStyle(
                color: _selectedDate == null ? Colors.grey[500] : null,
              ),
            ),
            const Spacer(),
            if (_selectedDate != null)
              GestureDetector(
                onTap: () => setState(() {
                  _selectedDate = null;
                  _selectedTime = null;
                  _hasAlarm = false;
                }),
                child: Icon(Icons.close, size: 16, color: Colors.grey[400]),
              )
            else
              Icon(
                _showCalendar
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector() {
    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: _selectedTime ?? TimeOfDay.now(),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppTheme.primaryColor,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) setState(() => _selectedTime = picked);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_outlined),
            const SizedBox(width: 12),
            Text(
              _selectedTime == null
                  ? 'Saat Seç (opsiyonel)'
                  : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
              style: TextStyle(
                color: _selectedTime == null ? Colors.grey[500] : null,
              ),
            ),
            const Spacer(),
            if (_selectedTime != null)
              GestureDetector(
                onTap: () => setState(() {
                  _selectedTime = null;
                  _hasAlarm = false;
                }),
                child: Icon(Icons.close, size: 16, color: Colors.grey[400]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return TableCalendar(
      firstDay: DateTime.now(),
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: _selectedDate ?? DateTime.now(),
      selectedDayPredicate: (day) =>
          _selectedDate != null && isSameDay(_selectedDate!, day),
      onDaySelected: (selected, _) {
        setState(() {
          _selectedDate = selected;
          _showCalendar = false;
        });
      },
      calendarStyle: CalendarStyle(
        selectedDecoration: const BoxDecoration(
          color: AppTheme.primaryColor,
          shape: BoxShape.circle,
        ),
        todayDecoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
      ),
      headerStyle: const HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
      ),
    );
  }
}
