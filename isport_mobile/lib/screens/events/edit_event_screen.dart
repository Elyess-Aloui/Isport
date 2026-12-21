import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../models/sport_event.dart';
import '../../services/event_service.dart';
import '../../widgets/common/alert_banner.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/events/event_form.dart';

/// US-06 : modification | US-07 : annulation.
/// Miroir de `frontend/src/pages/EditEvent.jsx` (avec pré-remplissage complet).
class EditEventScreen extends StatefulWidget {
  final int eventId;

  const EditEventScreen({super.key, required this.eventId});

  @override
  State<EditEventScreen> createState() => _EditEventScreenState();
}

class _EditEventScreenState extends State<EditEventScreen> {
  final EventService _eventService = EventService();
  SportEvent? _event;
  String? _error;
  bool _cancelling = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final e = await _eventService.getEvent(widget.eventId);
      if (mounted) setState(() => _event = e);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _handleCancel() async {
    final ok = await showConfirmDialog(
      context,
      title: "Annuler l'événement",
      message: 'Annuler cet événement ? Cette action est définitive.',
      confirmLabel: "Confirmer l'annulation",
      cancelLabel: 'Retour',
    );
    if (!ok) return;

    setState(() => _cancelling = true);
    try {
      await _eventService.cancelEvent(widget.eventId);
      if (!mounted) return;
      Navigator.of(context).pop('cancelled');
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const IsportAppBar(
        showUserActions: false,
        showBackButton: true,
        backLabel: 'Retour au tableau de bord',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 36),
        children: [
          const Text(
            "Modifier l'événement",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 14),
          if (_error != null) AlertBanner.error(_error!),
          if (_event == null)
            const Text('Chargement...', style: TextStyle(color: AppColors.grey))
          else ...[
            EventForm(
              initial: _event,
              submitLabel: 'Enregistrer les modifications',
              onSubmit: (payload) async {
                await _eventService.updateEvent(widget.eventId, payload);
                if (context.mounted) {
                  Navigator.of(context).pop('updated');
                }
              },
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: _cancelling ? null : _handleCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: Text(
                _cancelling ? 'Annulation...' : "Annuler l'événement",
              ),
            ),
          ],
        ],
      ),
    );
  }
}
