package com.tranminhquan.web_api.service.impl;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.GoogleAuthRequest;
import com.tranminhquan.web_api.entity.User;
import com.tranminhquan.web_api.repository.UserRepository;
import com.tranminhquan.web_api.service.GoogleOAuthService;
import com.tranminhquan.web_api.service.JwtService;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class GoogleOAuthServiceImpl implements GoogleOAuthService {

    private final UserRepository userRepository;
    private final JwtService jwtService;

    @Override
    public AuthResponse loginWithGoogle(GoogleAuthRequest request) {

        try {

            // =========================
            // CHECK INPUT
            // =========================
            if (request == null || request.getIdToken() == null) {
                throw new RuntimeException("idToken is null");
            }

            // 🔥 FIX QUAN TRỌNG: CLEAN TOKEN
            String token = request.getIdToken()
                    .replaceAll("\\s+", "")
                    .trim();

            System.out.println("🔥 CLEAN TOKEN RECEIVED");
            System.out.println("TOKEN: " + token);

            // =========================
            // VERIFY FIREBASE TOKEN
            // =========================
            FirebaseToken decodedToken = FirebaseAuth.getInstance()
                    .verifyIdToken(token);

            String email = decodedToken.getEmail();
            String uid = decodedToken.getUid();
            String name = decodedToken.getName();

            if (name == null || name.isEmpty()) {
                name = "Google User";
            }

            if (email == null || email.isEmpty()) {
                throw new RuntimeException("Email missing from Firebase token");
            }

            System.out.println("🔥 GOOGLE LOGIN SUCCESS");
            System.out.println("UID: " + uid);
            System.out.println("EMAIL: " + email);

            // =========================
            // FIND OR CREATE USER
            // =========================
            User user = userRepository.findByEmail(email).orElse(null);

            if (user == null) {
                user = new User();
                user.setEmail(email);
                user.setName(name);
                user.setProvider(User.AuthProvider.GOOGLE);
                user.setPassword(null);

                user = userRepository.save(user);
            }

            // =========================
            // JWT GENERATE
            // =========================
            String jwt = jwtService.generateToken(email);

            return new AuthResponse(
                    jwt,
                    user.getName(),
                    user.getEmail(),
                    "Google login success"
            );

        } catch (Exception e) {

            System.out.println("🔥 GOOGLE LOGIN ERROR FULL:");
            e.printStackTrace();

            throw new RuntimeException(e.getMessage());
        }
    }
}