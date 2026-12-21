import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../services/event_service.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/events/event_form.dart';

/// US-05 : création d'un événement (miroir de `frontend/src/pages/CreateEvent.jsx`).
class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eventService = EventService();

    return Scaffold(
      appBar: const IsportAppBar(
        showUserActions: false,
        showBackButton: true,
        backLabel: 'Retour',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 36),
        children: [
          const Text(
            'Créer un événement',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          EventForm(
            submitLabel: "Créer l'événement",
            onSubmit: (payload) async {
              await eventService.createEvent(payload);
              if (context.mounted) {
                Navigator.of(context).pop('created');
              }
            },
          ),
        ],
      ),
    );
  }
}
