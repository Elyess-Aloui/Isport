// la logique : créer, modifier, annuler, supprimer, lister, rejoindre, quitter

package com.isport.service;

import com.isport.dto.EventDto;
import com.isport.dto.EventRequest;
import com.isport.dto.ParticipantDto;
import com.isport.exception.ApiException;
import com.isport.model.Event;
import com.isport.model.EventStatus;
import com.isport.model.NotificationType;
import com.isport.model.Participation;
import com.isport.model.User;
import com.isport.repository.EventRepository;
import com.isport.repository.MessageRepository;
import com.isport.repository.ParticipationRepository;
import com.isport.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

@Service
public class EventService {

    private final EventRepository eventRepository;
    private final UserRepository userRepository;
    private final ParticipationRepository participationRepository;
    private final MessageRepository messageRepository;
    private final NotificationService notificationService;

    public EventService(EventRepository eventRepository,
                        UserRepository userRepository,
                        ParticipationRepository participationRepository,
                        MessageRepository messageRepository,
                        NotificationService notificationService) {
        this.eventRepository = eventRepository;
        this.userRepository = userRepository;
        this.participationRepository = participationRepository;
        this.messageRepository = messageRepository;
        this.notificationService = notificationService;
    }

    // US-05 : tout joueur connecte peut creer un evenement et en devient l'organisateur
    @Transactional
    public EventDto create(EventRequest req, String email) {
        User user = findUser(email);
        Event event = new Event();
        event.setCreateur(user);
        apply(event, req);
        Event saved = eventRepository.save(event);
        // L'organisateur est aussi un joueur : il est inscrit automatiquement
        participationRepository.save(new Participation(saved, user));
        refreshStatut(saved, 1);
        return toDto(saved, email);
    }

    // Liste des evenements a venir (non annules)
    @Transactional(readOnly = true)
    public List<EventDto> listUpcoming(String email) {
        return eventRepository
                .findByDateHeureAfterAndStatutNotOrderByDateHeureAsc(LocalDateTime.now(), EventStatus.ANNULE)
                .stream().map(e -> toDto(e, email)).toList();
    }

    // Evenements crees par l'utilisateur connecte (y compris annules et passes)
    @Transactional(readOnly = true)
    public List<EventDto> listMine(String email) {
        return eventRepository.findByCreateurEmailOrderByDateHeureAsc(email)
                .stream().map(e -> toDto(e, email)).toList();
    }

    @Transactional(readOnly = true)
    public EventDto get(Long id, String email) {
        return toDto(find(id), email);
    }

    // US-06 : modification reservee au createur
    @Transactional
    public EventDto update(Long id, EventRequest req, String email) {
        Event event = findForUpdate(id);
        checkOwner(event, email);
        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "Un événement annulé ne peut plus être modifié");
        }
        if (event.getDateHeure().isBefore(LocalDateTime.now())) {
            throw new ApiException(HttpStatus.CONFLICT, "Un événement passé ne peut plus être modifié");
        }
        int inscrits = (int) participationRepository.countByEventId(id);
        if (req.maxParticipants() < inscrits) {
            throw new ApiException(HttpStatus.CONFLICT,
                    "Le maximum ne peut pas être inférieur au nombre d'inscrits (" + inscrits + ")");
        }
        apply(event, req);
        refreshStatut(event, inscrits);
        // US-16 : on prévient les inscrits que l'événement a changé
        notificationService.notifyMembers(event, email, NotificationType.EVENEMENT_MODIFIE,
                "L'événement « " + event.getTitre() + " » a été modifié");
        return toDto(event, email);
    }

    // US-07 : annulation logique (le statut passe a ANNULE, l'historique est conserve)
    @Transactional
    public EventDto cancel(Long id, String email) {
        Event event = find(id);
        checkOwner(event, email);
        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet événement est déjà annulé");
        }
        event.setStatut(EventStatus.ANNULE);
        // US-16 : on prévient les inscrits que l'événement est annulé
        notificationService.notifyMembers(event, email, NotificationType.EVENEMENT_ANNULE,
                "L'événement « " + event.getTitre() + " » a été annulé");
        return toDto(event, email);
    }

    // Suppression definitive, reservee a l'organisateur
    @Transactional
    public void delete(Long id, String email) {
        Event event = find(id);
        checkOwner(event, email);
        notificationService.deleteByEvent(id);       // supprime d'abord les notifications
        messageRepository.deleteByEventId(id);       // puis les messages de la discussion
        participationRepository.deleteByEventId(id); // puis les inscriptions
        eventRepository.delete(event);
    }

    // US-12 : rejoindre un evenement
    @Transactional
    public EventDto join(Long id, String email) {
        Event event = findForUpdate(id);
        User user = findUser(email);

        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet événement est annulé");
        }
        if (event.getDateHeure().isBefore(LocalDateTime.now())) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet événement est déjà passé");
        }
        if (event.getCreateur().getEmail().equalsIgnoreCase(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "L'organisateur ne peut pas rejoindre son propre événement");
        }
        if (participationRepository.existsByEventIdAndUserEmail(id, email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Vous participez déjà à cet événement");
        }
        int inscrits = (int) participationRepository.countByEventId(id);
        if (inscrits >= event.getMaxParticipants()) {
            throw new ApiException(HttpStatus.CONFLICT, "Événement complet");
        }

        participationRepository.save(new Participation(event, user));
        refreshStatut(event, inscrits + 1); // US-14 : passe a COMPLET si le max est atteint
        return toDto(event, email);
    }

    // US-13 : quitter un evenement
    @Transactional
    public EventDto leave(Long id, String email) {
        Event event = findForUpdate(id);

        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet événement est annulé");
        }
        if (event.getDateHeure().isBefore(LocalDateTime.now())) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet événement est déjà passé");
        }
        Participation p = participationRepository.findByEventIdAndUserEmail(id, email)
                .orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "Vous ne participez pas à cet événement"));

        participationRepository.delete(p);
        int inscrits = (int) participationRepository.countByEventId(id) ;
        refreshStatut(event, inscrits); // une place se libere : COMPLET -> OUVERT
        return toDto(event, email);
    }

    // Liste des joueurs inscrits
    @Transactional(readOnly = true)
    public List<ParticipantDto> participants(Long id) {
        find(id);
        return participationRepository.findByEventIdOrderByJoinedAtAsc(id)
                .stream().map(ParticipantDto::from).toList();
    }

    private Event find(Long id) {
        return eventRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Événement introuvable"));
    }

    private Event findForUpdate(Long id) {
        return eventRepository.findByIdForUpdate(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Événement introuvable"));
    }

    private User findUser(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Non authentifié"));
    }

    private void checkOwner(Event event, String email) {
        if (!event.getCreateur().getEmail().equalsIgnoreCase(email)) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Seul l'organisateur peut effectuer cette action");
        }
    }

    // Recalcule OUVERT / COMPLET selon le nombre d'inscrits (un evenement annule reste annule)
    private void refreshStatut(Event event, int inscrits) {
        if (event.getStatut() == EventStatus.ANNULE) return;
        event.setStatut(inscrits >= event.getMaxParticipants() ? EventStatus.COMPLET : EventStatus.OUVERT);
    }

    private EventDto toDto(Event event, String email) {
        int inscrits = (int) participationRepository.countByEventId(event.getId());
        boolean joined = email != null
                && participationRepository.existsByEventIdAndUserEmail(event.getId(), email);
        return EventDto.from(event, inscrits, joined);
    }

    private static final Map<String, int[]> SPORT_LIMITS = Map.of(
            "football", new int[]{2, 11},
            "basket", new int[]{2, 10},
            "basketball", new int[]{2, 10},
            "tennis", new int[]{2, 4},
            "volley", new int[]{2, 12},
            "volleyball", new int[]{2, 12},
            "handball", new int[]{2, 14},
            "padel", new int[]{2, 4}
    );

    private void validateLimits(String sport, int max) {
        int[] lim = SPORT_LIMITS.getOrDefault(sport.trim().toLowerCase(), new int[]{2, 100});
        if (max < lim[0] || max > lim[1]) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "Pour " + sport.trim() + ", le nombre de joueurs doit être entre " + lim[0] + " et " + lim[1]);
        }
    }

    private void apply(Event e, EventRequest r) {
        validateLimits(r.sport(), r.maxParticipants());
        e.setTitre(r.titre().trim());
        e.setSport(r.sport().trim());
        e.setDescription(r.description() == null ? null : r.description().trim());
        e.setDateHeure(r.dateHeure());
        e.setLieu(r.lieu().trim());
        e.setLatitude(r.latitude());
        e.setLongitude(r.longitude());
        e.setMaxParticipants(r.maxParticipants());
    }
}