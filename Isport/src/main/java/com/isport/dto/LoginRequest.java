package com.isport.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

// US-03 (connexion)
public record LoginRequest(
        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email n'est pas valide")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        String password
) {}