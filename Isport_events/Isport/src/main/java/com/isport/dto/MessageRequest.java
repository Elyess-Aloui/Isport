//données reçues quand on envoie un message

package com.isport.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record MessageRequest(
        @NotBlank(message = "Le message ne peut pas être vide")
        @Size(max = 500, message = "Le message ne doit pas dépasser 500 caractères")
        String contenu
) {}
