//une notification renvoyée au front

package com.isport.dto;

import com.isport.model.Notification;

import java.time.LocalDateTime;

public record NotificationDto(Long id, String type, String message, boolean lu,
                              LocalDateTime createdAt, Long eventId) {

    public static NotificationDto from(Notification n) {
        return new NotificationDto(n.getId(), n.getType().name(), n.getMessage(), n.isLu(),
                n.getCreatedAt(), n.getEvent().getId());
    }
}