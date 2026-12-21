// la logique du profil : consulter, modifier, mot de passe, historique, statistiques, photo

package com.isport.service;

import com.isport.dto.AuthResponse;
import com.isport.dto.ChangePasswordRequest;
import com.isport.dto.HistoryItemDto;
import com.isport.dto.ProfileDto;
import com.isport.dto.ProfileStatsDto;
import com.isport.dto.UpdateProfileRequest;
import com.isport.dto.UserDto;
import com.isport.exception.ApiException;
import com.isport.model.User;
import com.isport.repository.EventRepository;
import com.isport.repository.MessageRepository;
import com.isport.repository.ParticipationRepository;
import com.isport.repository.UserRepository;
import com.isport.security.JwtService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class ProfileService {

    private static final long MAX_PHOTO_SIZE = 2 * 1024 * 1024; // 2 Mo
    private static final Map<String, String> EXTENSIONS =
            Map.of("image/jpeg", "jpg", "image/png", "png", "image/webp", "webp");

    private static final String ORGANISATEUR = "ORGANISATEUR";
    private static final String PARTICIPANT = "PARTICIPANT";

    private final UserRepository userRepository;
    private final EventRepository eventRepository;
    private final ParticipationRepository participationRepository;
    private final MessageRepository messageRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final Path avatarDir;

    public ProfileService(UserRepository userRepository,
                          EventRepository eventRepository,
                          ParticipationRepository participationRepository,
                          MessageRepository messageRepository,
                          PasswordEncoder passwordEncoder,
                          JwtService jwtService,
                          @Value("${app.upload-dir}") String uploadDir) {
        this.userRepository = userRepository;
        this.eventRepository = eventRepository;
        this.participationRepository = participationRepository;
        this.messageRepository = messageRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.avatarDir = Paths.get(uploadDir, "avatars").toAbsolutePath().normalize();
    }

    // US-18 : consulter mon profil
    @Transactional(readOnly = true)
    public ProfileDto get(String email) {
        return ProfileDto.from(findUser(email));
    }

    // US-19 : modifier login et e-mail.
    // Le jeton JWT contient l'e-mail : on renvoie donc un nouveau jeton.
    @Transactional
    public AuthResponse update(String email, UpdateProfileRequest req) {
        User user = findUser(email);
        String newLogin = req.login().trim();
        String newEmail = req.email().trim().toLowerCase();

        if (!newLogin.equals(user.getLogin()) && userRepository.existsByLogin(newLogin)) {
            throw new ApiException(HttpStatus.CONFLICT, "Ce login est déjà utilisé");
        }
        if (!newEmail.equals(user.getEmail()) && userRepository.existsByEmail(newEmail)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet email est déjà utilisé");
        }

        user.setLogin(newLogin);
        user.setEmail(newEmail);
        userRepository.save(user);
        return new AuthResponse(jwtService.generateToken(user), UserDto.from(user));
    }

    // US-19 : changer le mot de passe (l'ancien est obligatoire)
    @Transactional
    public void changePassword(String email, ChangePasswordRequest req) {
        User user = findUser(email);

        if (!passwordEncoder.matches(req.currentPassword(), user.getPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Le mot de passe actuel est incorrect");
        }
        if (!req.newPassword().equals(req.confirmPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Les mots de passe ne correspondent pas");
        }
        if (passwordEncoder.matches(req.newPassword(), user.getPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST,
                    "Le nouveau mot de passe doit être différent de l'ancien");
        }
        user.setPassword(passwordEncoder.encode(req.newPassword()));
        userRepository.save(user);
    }

    // US-20 : historique = événements créés + événements rejoints, du plus récent au plus ancien
    @Transactional(readOnly = true)
    public List<HistoryItemDto> history(String email) {
        List<HistoryItemDto> items = new ArrayList<>();
        eventRepository.findByCreateurEmailOrderByDateHeureAsc(email)
                .forEach(e -> items.add(HistoryItemDto.from(e, ORGANISATEUR)));
        participationRepository.findByUserEmail(email)
                .forEach(p -> items.add(HistoryItemDto.from(p.getEvent(), PARTICIPANT)));
        items.sort(Comparator.comparing(HistoryItemDto::dateHeure).reversed());
        return items;
    }

    // US-21 : statistiques calculées à partir de l'historique
    @Transactional(readOnly = true)
    public ProfileStatsDto stats(String email) {
        List<HistoryItemDto> items = history(email);
        LocalDateTime now = LocalDateTime.now();

        long created = items.stream().filter(i -> ORGANISATEUR.equals(i.role())).count();
        long joined = items.stream().filter(i -> PARTICIPANT.equals(i.role())).count();
        long upcoming = items.stream()
                .filter(i -> i.dateHeure().isAfter(now) && !"ANNULE".equals(i.statut())).count();
        long past = items.stream().filter(i -> i.dateHeure().isBefore(now)).count();
        long messages = messageRepository.countByAuteurEmail(email);

        return new ProfileStatsDto(created, joined, upcoming, past, messages);
    }

    // US-22 : téléverser une photo de profil (JPG, PNG ou WEBP, 2 Mo maximum)
    @Transactional
    public ProfileDto uploadPhoto(String email, MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Aucun fichier envoyé");
        }
        if (file.getSize() > MAX_PHOTO_SIZE) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "La photo ne doit pas dépasser 2 Mo");
        }
        String extension = EXTENSIONS.get(file.getContentType());
        if (extension == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Format accepté : JPG, PNG ou WEBP");
        }

        User user = findUser(email);
        String filename = UUID.randomUUID() + "." + extension;
        try {
            Files.createDirectories(avatarDir);
            file.transferTo(avatarDir.resolve(filename));
        } catch (IOException e) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Impossible d'enregistrer la photo");
        }

        deletePhotoFile(user.getPhoto()); // on supprime l'ancienne photo
        user.setPhoto(filename);
        userRepository.save(user);
        return ProfileDto.from(user);
    }

    // US-22 : supprimer la photo (retour à l'avatar avec les initiales)
    @Transactional
    public ProfileDto removePhoto(String email) {
        User user = findUser(email);
        deletePhotoFile(user.getPhoto());
        user.setPhoto(null);
        userRepository.save(user);
        return ProfileDto.from(user);
    }

    // Lecture d'une photo (appelée par AvatarController)
    public Resource loadAvatar(String filename) {
        if (!filename.matches("[a-f0-9\\-]{36}\\.(jpg|png|webp)")) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Photo introuvable");
        }
        Path file = avatarDir.resolve(filename).normalize();
        if (!file.startsWith(avatarDir) || !Files.exists(file)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Photo introuvable");
        }
        return new FileSystemResource(file);
    }

    private void deletePhotoFile(String filename) {
        if (filename == null) return;
        try {
            Files.deleteIfExists(avatarDir.resolve(filename).normalize());
        } catch (IOException ignored) {
            // pas bloquant : le fichier restera simplement sur le disque
        }
    }

    private User findUser(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Non authentifié"));
    }
}