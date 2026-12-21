import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/utils/date_formatter.dart';

/// Bloc de recherche et filtres multicritères (miroir de `Dashboard.jsx`).
class EventFiltersCard extends StatelessWidget {
  final TextEditingController searchController;
  final TextEditingController lieuController;
  final List<String> sports;
  final String selectedSport;
  final DateTime? selectedDate;
  final String selectedStatut;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSportChanged;
  final ValueChanged<String> onLieuChanged;
  final ValueChanged<DateTime?> onDateChanged;
  final ValueChanged<String> onStatutChanged;
  final VoidCallback onReset;

  const EventFiltersCard({
    super.key,
    required this.searchController,
    required this.lieuController,
    required this.sports,
    required this.selectedSport,
    required this.selectedDate,
    required this.selectedStatut,
    required this.onSearchChanged,
    required this.onSportChanged,
    required this.onLieuChanged,
    required this.onDateChanged,
    required this.onStatutChanged,
    required this.onReset,
  });

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) onDateChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final validSport = sports.contains(selectedSport) ? selectedSport : '';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140E2A1F),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Rechercher un événement',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              hintText: 'Rechercher par titre ou sport...',
              prefixIcon: Icon(Icons.search, size: 20, color: AppColors.grey),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: validSport,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Sport'),
            items: [
              const DropdownMenuItem(value: '', child: Text('Tous les sports')),
              ...sports.map((s) => DropdownMenuItem(value: s, child: Text(s))),
            ],
            onChanged: (v) => onSportChanged(v ?? ''),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: lieuController,
            onChanged: onLieuChanged,
            decoration: const InputDecoration(
              hintText: 'Lieu...',
              prefixIcon:
                  Icon(Icons.location_on_outlined, size: 20, color: AppColors.grey),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _pickDate(context),
            borderRadius: BorderRadius.circular(8),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date',
                suffixIcon: selectedDate != null
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => onDateChanged(null),
                      )
                    : const Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(
                selectedDate != null
                    ? DateFormatter.isoDate(selectedDate!)
                    : 'Toutes les dates',
                style: TextStyle(
                  color:
                      selectedDate != null ? AppColors.dark : AppColors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedStatut,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Statut'),
            items: const [
              DropdownMenuItem(value: '', child: Text('Tous les statuts')),
              DropdownMenuItem(value: 'OUVERT', child: Text('Ouvert')),
              DropdownMenuItem(value: 'COMPLET', child: Text('Complet')),
            ],
            onChanged: (v) => onStatutChanged(v ?? ''),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: onReset,
              child: const Text('Réinitialiser les filtres'),
            ),
          ),
        ],
      ),
    );
  }
}
