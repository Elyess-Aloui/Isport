// US-21 : statistiques d'activité du joueur

package com.isport.dto;

public record ProfileStatsDto(long eventsCreated, long eventsJoined,
                              long upcomingEvents, long pastEvents, long messagesSent) {}