//données renvoyées au front

package com.isport.dto;

import com.isport.model.Event;

import java.time.LocalDateTime;

public record EventDto(
        Long id, String titre, String sport, String description,
        LocalDateTime dateHeure, String lieu, Double latitude, Double longitude,
        int maxParticipants, String statut, Long createurId, String createurLogin,
        int participantsCount, boolean joined
) {
    public static EventDto from(Event e, int participantsCount, boolean joined) {
        return new EventDto(e.getId(), e.getTitre(), e.getSport(), e.getDescription(),
                e.getDateHeure(), e.getLieu(), e.getLatitude(), e.getLongitude(),
                e.getMaxParticipants(), e.getStatut().name(),
                e.getCreateur().getId(), e.getCreateur().getLogin(),
                participantsCount, joined);
    }
}