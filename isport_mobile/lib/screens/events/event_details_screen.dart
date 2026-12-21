import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme.dart';
import '../../core/state/auth_controller.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/participant.dart';
import '../../models/sport_event.dart';
import '../../services/event_service.dart';
import '../../services/geocoding_service.dart';
import '../../widgets/common/alert_banner.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/events/event_chat.dart';

/// Page détails d'un événement (US-12, US-13, US-14, SCRUM1-17).
/// Miroir de `frontend/src/pages/EventDetails.jsx`.
class EventDetailsScreen extends StatefulWidget {
  final int eventId;

  const EventDetailsScreen({super.key, required this.eventId});

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final EventService _eventService = EventService();

  SportEvent? _event;
  List<Participant> _participants = [];
  LatLng? _mapPoint;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _eventService.getEvent(widget.eventId),
        _eventService.getParticipants(widget.eventId),
      ]);
      final loadedEvent = results[0] as SportEvent;
      LatLng? point;
      if (loadedEvent.latitude != null && loadedEvent.longitude != null) {
        point = LatLng(loadedEvent.latitude!, loadedEvent.longitude!);
      } else if (loadedEvent.lieu.trim().isNotEmpty) {
        final geo = await GeocodingService.searchPlace(loadedEvent.lieu);
        point = geo?.position;
      }
      if (!mounted) return;
      setState(() {
        _event = loadedEvent;
        _participants = results[1] as List<Participant>;
        _mapPoint = point;
        _error = null;
      });
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openMap(SportEvent event) async {
    final query = (event.latitude != null && event.longitude != null)
        ? '${event.latitude},${event.longitude}'
        : event.lieu;
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      setState(() => _error = "Impossible d'ouvrir la carte.");
    }
  }

  Future<void> _handleParticipation({required bool join}) async {
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });

    try {
      final updated = join
          ? await _eventService.joinEvent(widget.eventId)
          : await _eventService.leaveEvent(widget.eventId);
      final participants = await _eventService.getParticipants(widget.eventId);
      if (!mounted) return;
      setState(() {
        _event = updated;
        _participants = participants;
        _notice = join
            ? "Vous avez rejoint l'événement."
            : "Vous avez quitté l'événement.";
      });
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
      // Recharge pour afficher l'état réel (ex : événement devenu complet entre-temps)
      try {
        final refreshed = await _eventService.getEvent(widget.eventId);
        final participants = await _eventService.getParticipants(widget.eventId);
        if (mounted) {
          setState(() {
            _event = refreshed;
            _participants = participants;
          });
        }
      } catch (_) {}
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).user;

    return Scaffold(
      appBar: const IsportAppBar(
        showUserActions: false,
        showBackButton: true,
        backLabel: 'Retour aux événements',
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.green),
            )
          : _event == null
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: AlertBanner.error(
                    _error ?? 'Événement introuvable.',
                  ),
                )
              : _buildBody(context, _event!, user!),
    );
  }

  Widget _buildBody(BuildContext context, SportEvent event, user) {
    final isOwner = event.createurId == user.id;
    final passe = event.isPast;
    final annule = event.isCancelled;
    final complet = event.participantsCount >= event.maxParticipants;
    final actif = !annule && !passe;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 36),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Retour aux événements'),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          event.titre,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 14),
        _InfoLine(text: '🏅 Sport : ${event.sport}'),
        _InfoLine(text: '📅 Date : ${DateFormatter.fullDateTime(event.dateHeure)}'),
        _InfoLine(text: '📍 Lieu : ${event.lieu}'),
        const SizedBox(height: 8),

        // Carte interactive + bouton Google Maps (équivalent de l'iframe Google Maps du web)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.boxBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.softGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        const Icon(Icons.map_outlined, color: AppColors.green),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Localisation du match',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.dark,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          event.lieu,
                          style: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_mapPoint != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 260,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: _mapPoint!,
                        initialZoom: 14,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.isport.isport_mobile',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _mapPoint!,
                              width: 44,
                              height: 44,
                              child: const Icon(
                                Icons.location_pin,
                                color: AppColors.green,
                                size: 42,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _openMap(event),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Ouvrir dans Google Maps'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),
        _InfoLine(text: '👤 Organisateur : ${event.createurLogin}'),
        const SizedBox(height: 16),
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          (event.description != null && event.description!.trim().isNotEmpty)
              ? event.description!.trim()
              : 'Aucune description disponible.',
          style: const TextStyle(
            color: AppColors.textBody,
            fontSize: 14.5,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 16),
        if (_notice != null) AlertBanner.success(_notice!),
        if (_error != null) AlertBanner.error(_error!),

        // 1. Compteur + statut
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.boxBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '👥 Participants : ${event.participantsCount} / ${event.maxParticipants}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
              ),
              StatusBadge.fromStatut(event.statut),
            ],
          ),
        ),

        // 2. Bouton selon l'état (US-12, US-13, US-14)
        const SizedBox(height: 12),
        if (isOwner && actif)
          const Text(
            "Vous êtes l'organisateur de cet événement.",
            style: TextStyle(color: AppColors.grey),
          ),
        if (!isOwner && actif && event.joined)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: _busy ? null : () => _handleParticipation(join: false),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: Text(_busy ? 'Traitement...' : 'Quitter'),
            ),
          ),
        if (!isOwner && actif && !event.joined && !complet)
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton(
              onPressed: _busy ? null : () => _handleParticipation(join: true),
              child: Text(_busy ? 'Traitement...' : 'Rejoindre'),
            ),
          ),
        if (!isOwner && actif && !event.joined && complet)
          const Text('Événement complet',
              style: TextStyle(color: AppColors.grey)),
        if (annule)
          const Text('Cet événement est annulé.',
              style: TextStyle(color: AppColors.grey)),
        if (!annule && passe)
          const Text('Cet événement est terminé.',
              style: TextStyle(color: AppColors.grey)),

        // 3. Liste des joueurs inscrits
        const SizedBox(height: 22),
        const Text(
          'Joueurs inscrits',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 8),
        if (_participants.isEmpty)
          const Text(
            'Aucun joueur inscrit pour le moment.',
            style: TextStyle(color: AppColors.grey),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.divider),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _participants.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.divider),
              itemBuilder: (_, idx) {
                final p = _participants[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.softGreen,
                        child: Text(
                          p.initials,
                          style: const TextStyle(
                            color: AppColors.green,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        p.login,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

        // 4. Discussion (organisateur + joueurs inscrits)
        if (isOwner || event.joined)
          EventChat(
            eventId: event.id,
            user: user,
            isOwner: isOwner,
            closed: annule,
          )
        else
          const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Text(
              "🔒 Rejoignez l'événement pour accéder à la discussion.",
              style: TextStyle(color: AppColors.grey),
            ),
          ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String text;
  const _InfoLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          color: AppColors.dark,
          height: 1.4,
        ),
      ),
    );
  }
}
