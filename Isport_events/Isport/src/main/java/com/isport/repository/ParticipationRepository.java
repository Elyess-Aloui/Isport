//accès à la base pour les inscriptions

package com.isport.repository;

import com.isport.model.Participation;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ParticipationRepository extends JpaRepository<Participation, Long> {

    // Nombre d'inscrits (compteur 1/2)
    long countByEventId(Long eventId);

    // Est-ce que ce joueur est déjà inscrit ? (bouton Rejoindre / Quitter)
    boolean existsByEventIdAndUserEmail(Long eventId, String email);

    // Retrouver l'inscription pour la supprimer (Quitter)
    Optional<Participation> findByEventIdAndUserEmail(Long eventId, String email);

    // Liste des joueurs inscrits, du premier au dernier
    List<Participation> findByEventIdOrderByJoinedAtAsc(Long eventId);

    // Nettoyage quand l'événement est supprimé
    void deleteByEventId(Long eventId);

    // Les inscriptions d'un joueur (historique et statistiques)
    List<Participation> findByUserEmail(String email);
}