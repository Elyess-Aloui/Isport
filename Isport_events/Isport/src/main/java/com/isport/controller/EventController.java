//les routes /api/events

package com.isport.controller;

import com.isport.dto.EventDto;
import com.isport.dto.EventRequest;
import com.isport.dto.ParticipantDto;
import com.isport.service.EventService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/events")
public class EventController {

    private final EventService eventService;

    public EventController(EventService eventService) {
        this.eventService = eventService;
    }

    // US-05
    @PostMapping
    public ResponseEntity<EventDto> create(@Valid @RequestBody EventRequest request, Authentication auth) {
        return ResponseEntity.status(HttpStatus.CREATED).body(eventService.create(request, auth.getName()));
    }

    // Evenements a venir (tableau de bord)
    @GetMapping
    public List<EventDto> upcoming(Authentication auth) {
        return eventService.listUpcoming(auth.getName());
    }

    // Evenements de l'utilisateur connecte
    @GetMapping("/mine")
    public List<EventDto> mine(Authentication auth) {
        return eventService.listMine(auth.getName());
    }

    @GetMapping("/{id}")
    public EventDto get(@PathVariable Long id, Authentication auth) {
        return eventService.get(id, auth.getName());
    }

    // US-06
    @PutMapping("/{id}")
    public EventDto update(@PathVariable Long id, @Valid @RequestBody EventRequest request, Authentication auth) {
        return eventService.update(id, request, auth.getName());
    }

    // US-07
    @PatchMapping("/{id}/cancel")
    public EventDto cancel(@PathVariable Long id, Authentication auth) {
        return eventService.cancel(id, auth.getName());
    }

    // Suppression definitive
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, Authentication auth) {
        eventService.delete(id, auth.getName());
        return ResponseEntity.noContent().build();
    }

    // US-12 : rejoindre
    @PostMapping("/{id}/join")
    public EventDto join(@PathVariable Long id, Authentication auth) {
        return eventService.join(id, auth.getName());
    }

    // US-13 : quitter
    @DeleteMapping("/{id}/join")
    public EventDto leave(@PathVariable Long id, Authentication auth) {
        return eventService.leave(id, auth.getName());
    }

    // Joueurs inscrits
    @GetMapping("/{id}/participants")
    public List<ParticipantDto> participants(@PathVariable Long id) {
        return eventService.participants(id);
    }
}