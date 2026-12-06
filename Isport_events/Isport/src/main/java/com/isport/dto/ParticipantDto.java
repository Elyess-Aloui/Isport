//un joueur inscrit à un événement (liste "Joueurs inscrits")

package com.isport.dto;

import com.isport.model.Participation;

public record ParticipantDto(Long id, String login) {
    public static ParticipantDto from(Participation p) {
        return new ParticipantDto(p.getUser().getId(), p.getUser().getLogin());
    }
}