       // la logique : créer, modifier, annuler, supprimer, lister

package com.isport.service;

import com.isport.dto.EventDto;
import com.isport.dto.EventRequest;
import com.isport.exception.ApiException;
import com.isport.model.Event;
import com.isport.model.EventStatus;
import com.isport.model.User;
import com.isport.repository.EventRepository;
import com.isport.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class EventService {

    private final EventRepository eventRepository;
    private final UserRepository userRepository;

    public EventService(EventRepository eventRepository, UserRepository userRepository) {
        this.eventRepository = eventRepository;
        this.userRepository = userRepository;
    }

    // US-05 : tout joueur connecte peut creer un evenement et en devient l'organisateur
    @Transactional
    public EventDto create(EventRequest req, String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Non authentifié"));
        Event event = new Event();
        event.setCreateur(user);
        apply(event, req);
        return EventDto.from(eventRepository.save(event));
    }

    // Liste des evenements a venir (non annules)
    @Transactional(readOnly = true)
    public List<EventDto> listUpcoming() {
        return eventRepository
                .findByDateHeureAfterAndStatutNotOrderByDateHeureAsc(LocalDateTime.now(), EventStatus.ANNULE)
                .stream().map(EventDto::from).toList();
    }

    // Evenements crees par l'utilisateur connecte (y compris annules et passes)
    @Transactional(readOnly = true)
    public List<EventDto> listMine(String email) {
        return eventRepository.findByCreateurEmailOrderByDateHeureAsc(email)
                .stream().map(EventDto::from).toList();
    }

    @Transactional(readOnly = true)
    public EventDto get(Long id) {
        return EventDto.from(find(id));
    }

    // US-06 : modification reservee au createur
    @Transactional
    public EventDto update(Long id, EventRequest req, String email) {
        Event event = find(id);
        checkOwner(event, email);
        if (event.getStatut() == EventStatus.ANNULE) {
            throw new ApiException(HttpStatus.CONFLICT, "Un événement annulé ne peut plus être modifié");
        }
        if (event.getDateHeure().isBefore(LocalDateTime.now())) {
            throw new ApiException(HttpStatus.CONFLICT, "Un événement passé ne peut plus être modifié");
        }
        // NB : quand la participation (US-12/14) sera ajoutee, refuser ici un maxParticipants
        // inferieur au nombre d'inscrits et recalculer le statut OUVERT/COMPLET.
        apply(event, req);
        return EventDto.from(event);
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
        // Les notifications aux participants (US-16) pourront etre declenchees ici.
        return EventDto.from(event);
    }

    // Suppression definitive, reservee a l'organisateur
    @Transactional
    public void delete(Long id, String email) {
        Event event = find(id);
        checkOwner(event, email);
        // NB : quand la participation (US-12) existera, supprimer aussi les inscriptions liees.
        eventRepository.delete(event);
    }

    private Event find(Long id) {
        return eventRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Événement introuvable"));
    }

    private void checkOwner(Event event, String email) {
        if (!event.getCreateur().getEmail().equalsIgnoreCase(email)) {
            throw new ApiException(HttpStatus.FORBIDDEN, "Seul l'organisateur peut effectuer cette action");
        }
    }

    private void apply(Event e, EventRequest r) {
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
