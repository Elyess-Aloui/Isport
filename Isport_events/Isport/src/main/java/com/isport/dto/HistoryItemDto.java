// US-20 : une ligne de l'historique (événement créé ou rejoint)

package com.isport.dto;

import com.isport.model.Event;

import java.time.LocalDateTime;

public record HistoryItemDto(Long eventId, String titre, String sport, String lieu,
                             LocalDateTime dateHeure, String statut, String role) {

    public static HistoryItemDto from(Event e, String role) {
        return new HistoryItemDto(e.getId(), e.getTitre(), e.getSport(), e.getLieu(),
                e.getDateHeure(), e.getStatut().name(), role);
    }
}