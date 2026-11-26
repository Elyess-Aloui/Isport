package com.isport.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// US-01 (inscription) + US-02 (validation des champs)
public record RegisterRequest(
        @NotBlank(message = "Le login est obligatoire")
        @Size(min = 3, max = 30, message = "Le login doit contenir entre 3 et 30 caractères")
        String login,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email n'est pas valide")
        String email,

        @NotBlank(message = "Le mot de passe est obligatoire")
        @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
        String password,

        @NotBlank(message = "La confirmation du mot de passe est obligatoire")
        String confirmPassword
) {}