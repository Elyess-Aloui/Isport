import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/state/auth_controller.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/sport_event.dart';
import '../../services/event_service.dart';
import '../../widgets/common/alert_banner.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/isport_app_bar.dart';
import '../../widgets/events/event_card.dart';
import '../../widgets/events/event_filters_card.dart';

/// Tableau de bord principal (miroir exact de `frontend/src/pages/Dashboard.jsx`).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final EventService _eventService = EventService();
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _lieuCtrl = TextEditingController();

  List<SportEvent> _mine = [];
  List<SportEvent> _upcoming = [];
  bool _loading = true;
  String? _error;
  String? _notice;

  // Filtres de recherche
  String _search = '';
  String _sport = '';
  String _lieu = '';
  DateTime? _date;
  String _statut = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _lieuCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        _eventService.myEvents(),
        _eventService.listEvents(),
      ]);
      if (!mounted) return;
      setState(() {
        _mine = results[0];
        _upcoming = results[1];
        _error = null;
      });
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openCreate() async {
    final result =
        await Navigator.of(context).pushNamed(AppRoutes.createEvent);
    if (!mounted) return;
    if (result == 'created') {
      setState(() => _notice = 'Événement créé avec succès.');
      _load();
    }
  }

  Future<void> _openEdit(SportEvent event) async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.editEvent,
      arguments: event.id,
    );
    if (!mounted) return;
    if (result == 'updated') {
      setState(() => _notice = 'Événement modifié.');
      _load();
    } else if (result == 'cancelled') {
      setState(() => _notice = 'Événement annulé.');
      _load();
    }
  }

  Future<void> _openDetails(SportEvent event) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.eventDetails,
      arguments: event.id,
    );
    if (mounted) _load();
  }

  Future<void> _handleCancel(SportEvent event) async {
    final ok = await showConfirmDialog(
      context,
      title: "Annuler l'événement",
      message: 'Annuler « ${event.titre} » ?',
      confirmLabel: "Annuler l'événement",
      cancelLabel: 'Retour',
    );
    if (!ok) return;

    try {
      await _eventService.cancelEvent(event.id);
      if (!mounted) return;
      setState(() => _notice = 'Événement annulé.');
      _load();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  Future<void> _handleDelete(SportEvent event) async {
    final ok = await showConfirmDialog(
      context,
      title: "Supprimer l'événement",
      message: 'Supprimer définitivement « ${event.titre} » ?',
      confirmLabel: 'Supprimer',
      cancelLabel: 'Retour',
    );
    if (!ok) return;

    try {
      await _eventService.deleteEvent(event.id);
      if (!mounted) return;
      setState(() => _notice = 'Événement supprimé.');
      _load();
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  void _resetFilters() {
    _searchCtrl.clear();
    _lieuCtrl.clear();
    setState(() {
      _search = '';
      _sport = '';
      _lieu = '';
      _date = null;
      _statut = '';
    });
  }

  List<SportEvent> get _filteredEvents {
    final query = _search.trim().toLowerCase();
    final lieuQuery = _lieu.trim().toLowerCase();
    final datePrefix = _date != null ? DateFormatter.isoDate(_date!) : '';

    return _upcoming.where((event) {
      final matchSearch = query.isEmpty ||
          event.titre.toLowerCase().contains(query) ||
          event.sport.toLowerCase().contains(query) ||
          event.lieu.toLowerCase().contains(query);

      final matchSport = _sport.isEmpty || event.sport == _sport;

      final matchLieu =
          lieuQuery.isEmpty || event.lieu.toLowerCase().contains(lieuQuery);

      final matchDate =
          datePrefix.isEmpty || event.dateHeure.startsWith(datePrefix);

      final matchStatut = _statut.isEmpty || event.statut == _statut;

      return matchSearch && matchSport && matchLieu && matchDate && matchStatut;
    }).toList();
  }

  List<String> get _availableSports {
    final set = <String>{};
    for (final e in _upcoming) {
      if (e.sport.trim().isNotEmpty) set.add(e.sport);
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthScope.of(context).user;
    final filtered = _filteredEvents;

    return Scaffold(
      appBar: const IsportAppBar(),
      body: RefreshIndicator(
        color: AppColors.green,
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 36),
          children: [
            // En-tête de bienvenue + bouton créer
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                Text(
                  'Bienvenue, ${user?.login ?? ''} !',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                ElevatedButton(
                  onPressed: _openCreate,
                  child: const Text('+ Créer un événement'),
                ),
              ],
            ),

            const SizedBox(height: 14),
            if (_notice != null) AlertBanner.success(_notice!),
            if (_error != null) AlertBanner.error(_error!),

            // Section : Mes événements
            const SizedBox(height: 18),
            const Text(
              'Mes événements',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),

            if (_loading)
              const Text('Chargement...',
                  style: TextStyle(color: AppColors.grey))
            else if (_mine.isEmpty)
              const Text(
                "Vous n'avez pas encore créé d'événement.",
                style: TextStyle(color: AppColors.grey),
              )
            else
              ..._mine.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: EventCard(
                    event: e,
                    isOwner: true,
                    onViewDetails: () => _openDetails(e),
                    onEdit: () => _openEdit(e),
                    onCancel: () => _handleCancel(e),
                    onDelete: () => _handleDelete(e),
                  ),
                ),
              ),

            // Section : Événements à venir
            const SizedBox(height: 24),
            const Text(
              'Événements à venir',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),

            EventFiltersCard(
              searchController: _searchCtrl,
              lieuController: _lieuCtrl,
              sports: _availableSports,
              selectedSport: _sport,
              selectedDate: _date,
              selectedStatut: _statut,
              onSearchChanged: (v) => setState(() => _search = v),
              onSportChanged: (v) => setState(() => _sport = v),
              onLieuChanged: (v) => setState(() => _lieu = v),
              onDateChanged: (v) => setState(() => _date = v),
              onStatutChanged: (v) => setState(() => _statut = v),
              onReset: _resetFilters,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                '${filtered.length} événement(s) trouvé(s)',
                style: const TextStyle(color: AppColors.grey, fontSize: 14),
              ),
            ),

            if (_loading)
              const Text('Chargement...',
                  style: TextStyle(color: AppColors.grey))
            else if (filtered.isEmpty)
              const Text(
                'Aucun événement ne correspond à votre recherche.',
                style: TextStyle(color: AppColors.grey),
              )
            else
              ...filtered.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: EventCard(
                    event: e,
                    isOwner: false,
                    onViewDetails: () => _openDetails(e),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
