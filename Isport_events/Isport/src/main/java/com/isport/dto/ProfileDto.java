//données du profil renvoyées au front (jamais le mot de passe)

package com.isport.dto;

import com.isport.model.User;

import java.time.LocalDateTime;

public record ProfileDto(Long id, String login, String email, String role,
                         LocalDateTime createdAt, String photoUrl) {

    public static ProfileDto from(User u) {
        String photoUrl = u.getPhoto() == null ? null : "/api/avatars/" + u.getPhoto();
        return new ProfileDto(u.getId(), u.getLogin(), u.getEmail(), u.getRole().name(),
                u.getCreatedAt(), photoUrl);
    }
}