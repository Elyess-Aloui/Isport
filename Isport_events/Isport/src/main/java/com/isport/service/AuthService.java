package com.isport.service;

import com.isport.dto.AuthResponse;
import com.isport.dto.LoginRequest;
import com.isport.dto.RegisterRequest;
import com.isport.dto.UserDto;
import com.isport.exception.ApiException;
import com.isport.model.User;
import com.isport.repository.UserRepository;
import com.isport.security.JwtService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@Service
public class AuthService {

    private static final Logger log = LoggerFactory.getLogger(AuthService.class);
    private static final long RESET_TOKEN_TTL_SECONDS = 15 * 60; // 15 minutes

    private record ResetTokenEntry(String email, Instant expiresAt) {}

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;
    private final Map<String, ResetTokenEntry> resetTokens = new ConcurrentHashMap<>();

    public AuthService(UserRepository userRepository,
                       PasswordEncoder passwordEncoder,
                       AuthenticationManager authenticationManager,
                       JwtService jwtService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    // US-01 + US-02 : inscription avec controles
    public UserDto register(RegisterRequest request) {
        if (!request.password().equals(request.confirmPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Les mots de passe ne correspondent pas");
        }

        String email = request.email().trim().toLowerCase();
        String login = request.login().trim();

        if (userRepository.existsByEmail(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet email est déjà utilisé");
        }
        if (userRepository.existsByLogin(login)) {
            throw new ApiException(HttpStatus.CONFLICT, "Ce login est déjà utilisé");
        }

        User user = new User();
        user.setLogin(login);
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(request.password()));
        return UserDto.from(userRepository.save(user));
    }

    // US-03 + US-04 : connexion puis creation du jeton JWT
    public AuthResponse login(LoginRequest request) {
        String email = request.email().trim().toLowerCase();

        // Lance BadCredentialsException si email ou mot de passe incorrect
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(email, request.password()));

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Email ou mot de passe incorrect"));

        return new AuthResponse(jwtService.generateToken(user), UserDto.from(user));
    }

    public UserDto me(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Non authentifié"));
        return UserDto.from(user);
    }

    public void forgotPassword(String email) {
        String normalizedEmail = email.trim().toLowerCase();

        userRepository.findByEmail(normalizedEmail).ifPresent(user -> {
            String token = UUID.randomUUID().toString();
            resetTokens.put(token, new ResetTokenEntry(
                    user.getEmail(),
                    Instant.now().plusSeconds(RESET_TOKEN_TTL_SECONDS)
            ));
            log.info("Password reset token generated for {}: {}", user.getEmail(), token);
        });
    }

    public void resetPassword(String token, String newPassword) {
        ResetTokenEntry entry = resetTokens.get(token);
        if (entry == null || Instant.now().isAfter(entry.expiresAt())) {
            resetTokens.remove(token);
            throw new ApiException(HttpStatus.BAD_REQUEST, "Jeton de réinitialisation invalide ou expiré");
        }

        User user = userRepository.findByEmail(entry.email())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));

        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
        resetTokens.remove(token);
    }
}