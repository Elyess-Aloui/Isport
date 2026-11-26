                        //données reçues + validations

package com.isport.dto;

import jakarta.validation.constraints.*;

import java.time.LocalDateTime;

// US-05 (creation) et US-06 (modification) : meme corps de requete
public record EventRequest(
        @NotBlank(message = "Le titre est obligatoire")
        @Size(max = 100, message = "Le titre ne doit pas dépasser 100 caractères")
        String titre,

        @NotBlank(message = "Le sport est obligatoire")
        @Size(max = 50, message = "Le sport ne doit pas dépasser 50 caractères")
        String sport,

        @Size(max = 1000, message = "La description ne doit pas dépasser 1000 caractères")
        String description,

        @NotNull(message = "La date et l'heure sont obligatoires")
        @Future(message = "La date doit être dans le futur")
        LocalDateTime dateHeure,

        @NotBlank(message = "Le lieu est obligatoire")
        @Size(max = 255, message = "Le lieu ne doit pas dépasser 255 caractères")
        String lieu,

        Double latitude,
        Double longitude,

        @NotNull(message = "Le nombre maximum de participants est obligatoire")
        @Min(value = 2, message = "Il faut au moins 2 participants")
        @Max(value = 100, message = "Maximum 100 participants")
        Integer maxParticipants
) {}
