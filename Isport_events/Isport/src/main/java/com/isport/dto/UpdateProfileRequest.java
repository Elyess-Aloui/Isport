// US-19 : modification du login et de l'e-mail

package com.isport.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record UpdateProfileRequest(
        @NotBlank(message = "Le login est obligatoire")
        @Size(min = 3, max = 30, message = "Le login doit contenir entre 3 et 30 caractères")
        String login,

        @NotBlank(message = "L'email est obligatoire")
        @Email(message = "L'email n'est pas valide")
        String email
) {}