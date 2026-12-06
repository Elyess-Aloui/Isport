//accès à la base

package com.isport.repository;

import com.isport.model.Event;
import com.isport.model.EventStatus;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface EventRepository extends JpaRepository<Event, Long> {
    // Evenements de l'organisateur (tous statuts), du plus proche au plus lointain
    List<Event> findByCreateurEmailOrderByDateHeureAsc(String email);

    // Evenements a venir non annules (tableau de bord)
    List<Event> findByDateHeureAfterAndStatutNotOrderByDateHeureAsc(LocalDateTime now, EventStatus statut);

    // Verrou : evite que 2 joueurs prennent la derniere place en meme temps
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select e from Event e where e.id = :id")
    Optional<Event> findByIdForUpdate(@Param("id") Long id);
}