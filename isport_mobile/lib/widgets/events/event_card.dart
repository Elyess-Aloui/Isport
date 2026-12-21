import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/constants/sport_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/sport_event.dart';
import '../common/status_badge.dart';

/// Carte d'événement moderne (miroir de `frontend/src/components/EventCard.jsx`).
class EventCard extends StatelessWidget {
  final SportEvent event;
  final bool isOwner;
  final VoidCallback onViewDetails;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  const EventCard({
    super.key,
    required this.event,
    required this.isOwner,
    required this.onViewDetails,
    this.onEdit,
    this.onCancel,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = event.isPast;
    final modifiable = isOwner && !event.isCancelled && !isPast;
    final imageUrl = SportConstants.getSportImage(event.sport);

    return Opacity(
      opacity: event.isCancelled ? 0.78 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14143C28),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image de couverture + label sport
            SizedBox(
              height: 185,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: const Color(0xFFE8F0EB)),
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Image.network(
                      SportConstants.defaultSportImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.softGreen,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.sports_soccer,
                          size: 48,
                          color: AppColors.green,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 13,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xD114281E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        event.sport.isNotEmpty ? event.sport : 'Sport',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Contenu de la carte
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          event.titre,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge.fromStatut(event.statut),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _MetaRow(
                    icon: '📅',
                    text: DateFormatter.mediumDateTime(event.dateHeure),
                  ),
                  const SizedBox(height: 8),
                  _MetaRow(icon: '📍', text: event.lieu),
                  const SizedBox(height: 8),
                  _MetaRow(
                    icon: '👥',
                    text:
                        'Participants : ${event.participantsCount} / ${event.maxParticipants}',
                  ),
                  if (event.description != null &&
                      event.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      event.description!.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textDesc,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: onViewDetails,
                    child: const Text('Voir les détails'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Organisé par ${event.createurLogin}${isPast ? ' · Terminé' : ''}',
                    style: const TextStyle(
                      color: AppColors.grey,
                      fontSize: 13,
                    ),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (modifiable && onEdit != null)
                          OutlinedButton(
                            onPressed: onEdit,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('Modifier'),
                          ),
                        if (modifiable && onCancel != null)
                          OutlinedButton(
                            onPressed: onCancel,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.warnBorder,
                              side: const BorderSide(color: AppColors.warnBorder),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('Annuler'),
                          ),
                        if (onDelete != null)
                          OutlinedButton(
                            onPressed: onDelete,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            child: const Text('Supprimer'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String icon;
  final String text;

  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textBody,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
