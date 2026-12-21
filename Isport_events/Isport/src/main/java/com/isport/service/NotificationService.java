// la logique des notifications : envoyer, lister, compter les non lues, marquer comme lues

package com.isport.service;

import com.isport.dto.NotificationDto;
import com.isport.exception.ApiException;
import com.isport.model.Event;
import com.isport.model.Notification;
import com.isport.model.NotificationType;
import com.isport.model.User;
import com.isport.repository.NotificationRepository;
import com.isport.repository.ParticipationRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final ParticipationRepository participationRepository;

    public NotificationService(NotificationRepository notificationRepository,
                               ParticipationRepository participationRepository) {
        this.notificationRepository = notificationRepository;
        this.participationRepository = participationRepository;
    }

    // Envoie une notification à l'organisateur et à tous les inscrits de l'événement,
    // sauf à la personne qui a fait l'action (inutile de la prévenir elle-même)
    @Transactional
    public void notifyMembers(Event event, String actorEmail, NotificationType type, String message) {
        Map<Long, User> members = new LinkedHashMap<>();
        User organisateur = event.getCreateur();
        members.put(organisateur.getId(), organisateur);
        participationRepository.findByEventIdOrderByJoinedAtAsc(event.getId())
                .forEach(p -> members.put(p.getUser().getId(), p.getUser()));

        List<Notification> notifications = members.values().stream()
                .filter(u -> !u.getEmail().equalsIgnoreCase(actorEmail))
                .map(u -> new Notification(u, event, type, message))
                .toList();
        notificationRepository.saveAll(notifications);
    }

    // US-16 : consulter mes notifications
    @Transactional(readOnly = true)
    public List<NotificationDto> list(String email) {
        return notificationRepository.findByDestinataireEmailOrderByCreatedAtDesc(email)
                .stream().map(NotificationDto::from).toList();
    }

    // US-17 : nombre de notifications non lues
    @Transactional(readOnly = true)
    public long unreadCount(String email) {
        return notificationRepository.countByDestinataireEmailAndLuFalse(email);
    }

    // Marquer une notification comme lue
    @Transactional
    public void markRead(Long id, String email) {
        Notification n = notificationRepository.findByIdAndDestinataireEmail(id, email)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Notification introuvable"));
        n.setLu(true);
    }

    // Tout marquer comme lu
    @Transactional
    public void markAllRead(String email) {
        notificationRepository.findByDestinataireEmailAndLuFalse(email)
                .forEach(n -> n.setLu(true));
    }

    // Appelé quand un événement est supprimé
    @Transactional
    public void deleteByEvent(Long eventId) {
        notificationRepository.deleteByEventId(eventId);
    }
}