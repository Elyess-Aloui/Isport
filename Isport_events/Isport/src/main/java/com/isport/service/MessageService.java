// la logique de la discussion : lire, envoyer, supprimer un message

package com.isport.service;

import com.isport.dto.MessageDto;
import com.isport.dto.MessageRequest;
import com.isport.exception.ApiException;
import com.isport.model.Event;
import com.isport.model.EventStatus;
import com.isport.model.Message;
import com.isport.model.NotificationType;
import com.isport.model.User;
import com.isport.repository.EventRepository;
import com.isport.repository.MessageRepository;
import com.isport.repository.ParticipationRepository;
import com.isport.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class MessageService {

    private final MessageRepository messageRepository;
    private final EventRepository eventRepository;
    private final UserRepository userRepository;
    private final ParticipationRepository participationRepository;
    private final NotificationService notificationService;

    public MessageService(MessageRepository messageRepository,
                          EventRepository eventRepository,
                          UserRepository userRepository,
                          ParticipationRepository participationRepository,
                          NotificationService notificationService) {
        this.messageRepository = messageRepository;
        this.eventRepository = eventRepository;
        this.userRepository = userRepository;
        this.participationRepository = participationRepository;
        this.notificationService = notificationService;
    }

    // Lire la discussion : réservé à l'organisateur et aux joueurs inscrits
    @Transactional(readOnly = true)
    public List<MessageDto> list(Long eventId, String email) {
        Event event = findEvent(eventId);
        checkMember(event, email);
        return messageRepository.findByEventIdOrderByCreatedAtAsc(eventId)
                .stream().map(MessageDto::from).toList();
    }

    // Envoyer un message
    @Transactional
    public MessageDto post(Long eventId, MessageRequest req, String email) {
        Event event = findEvent(eventId);
        checkMember(event, email);
        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "La discussion est fermée : l'événement est annulé");
        }
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Non authentifié"));
        Message saved = messageRepository.save(new Message(event, user, req.contenu().trim()));
        // US-16 : on prévient les autres membres qu'il y a un nouveau message
        notificationService.notifyMembers(event, email, NotificationType.NOUVEAU_MESSAGE,
                user.getLogin() + " a écrit dans « " + event.getTitre() + " »");
        return MessageDto.from(saved);
    }

    // Supprimer un message : son auteur ou l'organisateur de l'événement
    @Transactional
    public void delete(Long eventId, Long messageId, String email) {
        Message message = messageRepository.findById(messageId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Message introuvable"));
        if (!message.getEvent().getId().equals(eventId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Message introuvable");
        }
        boolean auteur = message.getAuteur().getEmail().equalsIgnoreCase(email);
        boolean organisateur = message.getEvent().getCreateur().getEmail().equalsIgnoreCase(email);
        if (!auteur && !organisateur) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Vous ne pouvez pas supprimer ce message");
        }
        messageRepository.delete(message);
    }

    private Event findEvent(Long id) {
        return eventRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Événement introuvable"));
    }

    // Seuls l'organisateur et les inscrits accèdent à la discussion
    private void checkMember(Event event, String email) {
        boolean organisateur = event.getCreateur().getEmail().equalsIgnoreCase(email);
        boolean inscrit = participationRepository.existsByEventIdAndUserEmail(event.getId(), email);
        if (!organisateur && !inscrit) {
            throw new ApiException(HttpStatus.FORBIDDEN,
                    "Rejoignez l'événement pour accéder à la discussion");
        }
    }
}