package com.isport.service;

import com.isport.dto.AuthResponse;
import com.isport.dto.LoginRequest;
import com.isport.dto.RegisterRequest;
import com.isport.dto.UserDto;
import com.isport.exception.ApiException;
import com.isport.model.User;
import com.isport.repository.UserRepository;
import com.isport.security.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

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
}