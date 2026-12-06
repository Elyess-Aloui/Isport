//message renvoyé au front

package com.isport.dto;

import com.isport.model.Message;

import java.time.LocalDateTime;

public record MessageDto(
        Long id, String contenu, Long auteurId, String auteurLogin,
        boolean organisateur, LocalDateTime createdAt
) {
    public static MessageDto from(Message m) {
        boolean organisateur = m.getEvent().getCreateur().getId().equals(m.getAuteur().getId());
        return new MessageDto(m.getId(), m.getContenu(),
                m.getAuteur().getId(), m.getAuteur().getLogin(),
                organisateur, m.getCreatedAt());
    }
}
