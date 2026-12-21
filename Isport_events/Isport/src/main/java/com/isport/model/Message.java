// un message de la discussion d'un événement (table messages)

package com.isport.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "messages")
public class Message {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "event_id", nullable = false)
    private Event event;

    @ManyToOne(fetch = FetchType.EAGER, optional = false)
    @JoinColumn(name = "auteur_id", nullable = false)
    private User auteur;

    @Column(nullable = false, length = 500)
    private String contenu;

    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    public Message() {}

    public Message(Event event, User auteur, String contenu) {
        this.event = event;
        this.auteur = auteur;
        this.contenu = contenu;
    }

    public Long getId() { return id; }
    public Event getEvent() { return event; }
    public User getAuteur() { return auteur; }
    public String getContenu() { return contenu; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
