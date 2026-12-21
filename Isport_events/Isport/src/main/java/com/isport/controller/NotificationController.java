//les routes /api/notifications

package com.isport.controller;

import com.isport.dto.NotificationDto;
import com.isport.dto.UnreadCountDto;
import com.isport.service.NotificationService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final NotificationService notificationService;

    public NotificationController(NotificationService notificationService) {
        this.notificationService = notificationService;
    }

    // US-16 : liste de mes notifications
    @GetMapping
    public List<NotificationDto> list(Authentication auth) {
        return notificationService.list(auth.getName());
    }

    // US-17 : nombre de non lues (la cloche)
    @GetMapping("/unread-count")
    public UnreadCountDto unreadCount(Authentication auth) {
        return new UnreadCountDto(notificationService.unreadCount(auth.getName()));
    }

    // Marquer une notification comme lue
    @PatchMapping("/{id}/read")
    public ResponseEntity<Void> markRead(@PathVariable Long id, Authentication auth) {
        notificationService.markRead(id, auth.getName());
        return ResponseEntity.noContent().build();
    }

    // Tout marquer comme lu
    @PatchMapping("/read-all")
    public ResponseEntity<Void> markAllRead(Authentication auth) {
        notificationService.markAllRead(auth.getName());
        return ResponseEntity.noContent().build();
    }
}