// une notification reçue par un joueur (table notifications)

package com.isport.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "notifications")
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // le joueur qui reçoit la notification
    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "destinataire_id", nullable = false)
    private User destinataire;

    // l'événement concerné (pour ouvrir la page au clic)
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "event_id", nullable = false)
    private Event event;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private NotificationType type;

    @Column(nullable = false, length = 500)
    private String message;

    // false = non lue (compteur US-17)
    @Column(nullable = false)
    private boolean lu = false;

    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    public Notification() {}

    public Notification(User destinataire, Event event, NotificationType type, String message) {
        this.destinataire = destinataire;
        this.event = event;
        this.type = type;
        this.message = message;
    }

    public Long getId() { return id; }
    public User getDestinataire() { return destinataire; }
    public Event getEvent() { return event; }
    public NotificationType getType() { return type; }
    public String getMessage() { return message; }
    public boolean isLu() { return lu; }
    public void setLu(boolean lu) { this.lu = lu; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}