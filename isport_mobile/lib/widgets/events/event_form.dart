import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/theme.dart';
import '../../core/constants/sport_constants.dart';
import '../../core/errors/api_exception.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/sport_event.dart';
import '../common/alert_banner.dart';
import 'location_picker_screen.dart';

/// Formulaire partagé par la création (US-05) et la modification (US-06).
/// Miroir exact de `frontend/src/components/EventForm.jsx`.
class EventForm extends StatefulWidget {
  final SportEvent? initial;
  final String submitLabel;
  final Future<void> Function(Map<String, dynamic> payload) onSubmit;

  const EventForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  late final TextEditingController _titreCtrl;
  late final TextEditingController _sportCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _lieuCtrl;
  late final TextEditingController _maxCtrl;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  double? _latitude;
  double? _longitude;
  Map<String, String> _errors = {};
  String? _serverError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _titreCtrl = TextEditingController(text: e?.titre ?? '');
    _sportCtrl = TextEditingController(text: e?.sport ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _lieuCtrl = TextEditingController(text: e?.lieu ?? '');
    _maxCtrl = TextEditingController(text: '${e?.maxParticipants ?? 10}');
    _latitude = e?.latitude;
    _longitude = e?.longitude;

    if (e != null) {
      final dt = DateFormatter.parse(e.dateHeure);
      if (dt != null) {
        _selectedDate = DateTime(dt.year, dt.month, dt.day);
        _selectedTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
      }
    }

    _sportCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _sportCtrl.dispose();
    _descCtrl.dispose();
    _lieuCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate != null && !_selectedDate!.isBefore(DateTime(now.year, now.month, now.day))
        ? _selectedDate!
        : now.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _pickLocationOnMap() async {
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLatitude: _latitude,
          initialLongitude: _longitude,
          initialQuery: _lieuCtrl.text,
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _latitude = picked.latitude;
        _longitude = picked.longitude;
        if (_lieuCtrl.text.trim().isEmpty &&
            picked.placeName != null &&
            picked.placeName!.isNotEmpty) {
          _lieuCtrl.text = picked.placeName!;
        }
      });
    }
  }

  Future<void> _handleSubmit() async {
    setState(() => _serverError = null);

    final found = Validators.validateEvent(
      titre: _titreCtrl.text,
      sport: _sportCtrl.text,
      lieu: _lieuCtrl.text,
      date: _selectedDate,
      hour: _selectedTime?.hour,
      minute: _selectedTime?.minute,
      maxParticipantsText: _maxCtrl.text,
    );

    setState(() => _errors = found);
    if (found.isNotEmpty) return;

    setState(() => _submitting = true);
    try {
      final payload = {
        'titre': _titreCtrl.text.trim(),
        'sport': _sportCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'dateHeure': DateFormatter.backendLocalDateTime(
          _selectedDate!,
          _selectedTime!.hour,
          _selectedTime!.minute,
        ),
        'lieu': _lieuCtrl.text.trim(),
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        'maxParticipants': int.parse(_maxCtrl.text.trim()),
      };
      await widget.onSubmit(payload);
    } on ApiException catch (err) {
      if (mounted) {
        setState(() {
          _errors = err.errors;
          _serverError = err.message;
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() => _serverError = err.toString());
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 5),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
            color: AppColors.dark,
          ),
        ),
      );

  Widget _fieldError(String key) {
    final msg = _errors[key];
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        msg,
        style: const TextStyle(color: AppColors.error, fontSize: 12.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sportText = _sportCtrl.text.trim();
    final limits = SportConstants.getLimits(sportText);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0E2A1F),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_serverError != null) AlertBanner.error(_serverError!),

          _label('Titre'),
          TextField(controller: _titreCtrl),
          _fieldError('titre'),

          _label('Sport'),
          TextField(
            controller: _sportCtrl,
            decoration: const InputDecoration(
              hintText: 'Football, basket, tennis...',
            ),
          ),
          _fieldError('sport'),

          _label('Description (facultatif)'),
          TextField(
            controller: _descCtrl,
            maxLines: 3,
          ),
          _fieldError('description'),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Date'),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          suffixIcon:
                              Icon(Icons.calendar_today_outlined, size: 18),
                        ),
                        child: Text(
                          _selectedDate != null
                              ? DateFormatter.isoDate(_selectedDate!)
                              : 'Choisir',
                          style: TextStyle(
                            color: _selectedDate != null
                                ? AppColors.dark
                                : AppColors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Heure'),
                    InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(8),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          suffixIcon: Icon(Icons.access_time, size: 18),
                        ),
                        child: Text(
                          _selectedTime != null
                              ? DateFormatter.isoTime(
                                  _selectedTime!.hour, _selectedTime!.minute)
                              : 'Choisir',
                          style: TextStyle(
                            color: _selectedTime != null
                                ? AppColors.dark
                                : AppColors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _fieldError('dateHeure'),

          _label('Lieu'),
          TextField(
            controller: _lieuCtrl,
            decoration: const InputDecoration(
              hintText: 'Adresse, stade, ville...',
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _pickLocationOnMap,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(
                  _latitude != null && _longitude != null
                      ? 'Modifier la position sur la carte'
                      : 'Choisir sur la carte',
                ),
              ),
              if (_latitude != null && _longitude != null)
                Text(
                  '📍 ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                  style: const TextStyle(color: AppColors.green, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
            ],
          ),
          _fieldError('lieu'),

          _label('Nombre maximum de participants'),
          TextField(
            controller: _maxCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 4),
          Text(
            'Limite pour ${sportText.isEmpty ? 'ce sport' : sportText} : ${limits.min} à ${limits.max} joueurs',
            style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
          ),
          _fieldError('maxParticipants'),

          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitting ? null : _handleSubmit,
            child: Text(_submitting ? 'Enregistrement...' : widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
