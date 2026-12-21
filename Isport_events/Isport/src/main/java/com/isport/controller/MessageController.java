//les routes /api/events/{id}/messages

package com.isport.controller;

import com.isport.dto.MessageDto;
import com.isport.dto.MessageRequest;
import com.isport.service.MessageService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/events/{eventId}/messages")
public class MessageController {

    private final MessageService messageService;

    public MessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    @GetMapping
    public List<MessageDto> list(@PathVariable Long eventId, Authentication auth) {
        return messageService.list(eventId, auth.getName());
    }

    @PostMapping
    public ResponseEntity<MessageDto> post(@PathVariable Long eventId,
                                           @Valid @RequestBody MessageRequest request,
                                           Authentication auth) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(messageService.post(eventId, request, auth.getName()));
    }

    @DeleteMapping("/{messageId}")
    public ResponseEntity<Void> delete(@PathVariable Long eventId,
                                       @PathVariable Long messageId,
                                       Authentication auth) {
        messageService.delete(eventId, messageId, auth.getName());
        return ResponseEntity.noContent().build();
    }
}
