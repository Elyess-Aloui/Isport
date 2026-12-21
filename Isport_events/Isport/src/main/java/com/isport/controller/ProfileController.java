//les routes /api/profile

package com.isport.controller;

import com.isport.dto.AuthResponse;
import com.isport.dto.ChangePasswordRequest;
import com.isport.dto.HistoryItemDto;
import com.isport.dto.ProfileDto;
import com.isport.dto.ProfileStatsDto;
import com.isport.dto.UpdateProfileRequest;
import com.isport.service.ProfileService;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/profile")
public class ProfileController {

    private final ProfileService profileService;

    public ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    // US-18 : consulter mon profil
    @GetMapping
    public ProfileDto get(Authentication auth) {
        return profileService.get(auth.getName());
    }

    // US-19 : modifier login / e-mail (renvoie un nouveau jeton)
    @PutMapping
    public AuthResponse update(@Valid @RequestBody UpdateProfileRequest request, Authentication auth) {
        return profileService.update(auth.getName(), request);
    }

    // US-19 : changer le mot de passe
    @PutMapping("/password")
    public ResponseEntity<Void> changePassword(@Valid @RequestBody ChangePasswordRequest request,
                                               Authentication auth) {
        profileService.changePassword(auth.getName(), request);
        return ResponseEntity.noContent().build();
    }

    // US-20 : historique des événements
    @GetMapping("/history")
    public List<HistoryItemDto> history(Authentication auth) {
        return profileService.history(auth.getName());
    }

    // US-21 : statistiques
    @GetMapping("/stats")
    public ProfileStatsDto stats(Authentication auth) {
        return profileService.stats(auth.getName());
    }

    // US-22 : téléverser une photo
    @PostMapping(value = "/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ProfileDto uploadPhoto(@RequestParam("file") MultipartFile file, Authentication auth) {
        return profileService.uploadPhoto(auth.getName(), file);
    }

    // US-22 : supprimer la photo
    @DeleteMapping("/photo")
    public ProfileDto removePhoto(Authentication auth) {
        return profileService.removePhoto(auth.getName());
    }
}