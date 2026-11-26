package com.isport.dto;

import com.isport.model.User;

public record UserDto(Long id, String login, String email, String role) {
    public static UserDto from(User u) {
        return new UserDto(u.getId(), u.getLogin(), u.getEmail(), u.getRole().name());
    }
}