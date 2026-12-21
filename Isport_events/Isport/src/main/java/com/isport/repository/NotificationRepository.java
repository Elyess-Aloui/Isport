//accès à la base pour les notifications

package com.isport.repository;

import com.isport.model.Notification;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    // Les notifications d'un joueur, de la plus récente à la plus ancienne (US-16)
    List<Notification> findByDestinataireEmailOrderByCreatedAtDesc(String email);

    // Nombre de notifications non lues (US-17)
    long countByDestinataireEmailAndLuFalse(String email);

    // Les non lues (pour « tout marquer comme lu »)
    List<Notification> findByDestinataireEmailAndLuFalse(String email);

    // Une notification, mais seulement si elle appartient bien à ce joueur
    Optional<Notification> findByIdAndDestinataireEmail(Long id, String email);

    // Nettoyage quand l'événement est supprimé
    void deleteByEventId(Long eventId);
}