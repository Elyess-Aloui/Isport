        //accès à la base

package com.isport.repository;

import com.isport.model.Event;
import com.isport.model.EventStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDateTime;
import java.util.List;

public interface EventRepository extends JpaRepository<Event, Long> {
    // Evenements de l'organisateur (tous statuts), du plus proche au plus lointain
    List<Event> findByCreateurEmailOrderByDateHeureAsc(String email);

    // Evenements a venir non annules (tableau de bord)
    List<Event> findByDateHeureAfterAndStatutNotOrderByDateHeureAsc(LocalDateTime now, EventStatus statut);
}
