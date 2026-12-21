//accès à la base pour les messages de discussion

package com.isport.repository;

import com.isport.model.Message;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MessageRepository extends JpaRepository<Message, Long> {

    // Messages d'un événement, du plus ancien au plus récent
    List<Message> findByEventIdOrderByCreatedAtAsc(Long eventId);

    // Nettoyage quand l'événement est supprimé
    void deleteByEventId(Long eventId);

    // Nombre de messages envoyes par un joueur (statistiques)
    long countByAuteurEmail(String email);
}