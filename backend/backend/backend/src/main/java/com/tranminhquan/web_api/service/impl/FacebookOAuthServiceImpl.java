package com.tranminhquan.web_api.service.impl;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.FacebookAuthRequest;
import com.tranminhquan.web_api.entity.User;
import com.tranminhquan.web_api.repository.UserRepository;
import com.tranminhquan.web_api.service.FacebookOAuthService;
import com.tranminhquan.web_api.service.JwtService;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class FacebookOAuthServiceImpl implements FacebookOAuthService {

    private final UserRepository userRepository;
    private final JwtService jwtService;

    private FirebaseToken verifyFacebookToken(FacebookAuthRequest request) {
        try {
            if (request == null || request.getIdToken() == null || request.getIdToken().isBlank()) {
                throw new RuntimeException("Facebook token không hợp lệ");
            }

            return FirebaseAuth.getInstance()
                    .verifyIdToken(request.getIdToken().trim());

        } catch (Exception e) {
            throw new RuntimeException("Xác thực Facebook thất bại: " + e.getMessage());
        }
    }

    private String getEmailFromToken(FirebaseToken decodedToken) {
        String email = decodedToken.getEmail();

        if (email == null || email.isBlank()) {
            String uid = decodedToken.getUid();
            email = uid + "@facebook.local";
        }

        return email.trim().toLowerCase();
    }

    private String getNameFromToken(FirebaseToken decodedToken) {
        String name = decodedToken.getName();

        if (name == null || name.isBlank()) {
            name = "Facebook User";
        }

        return name;
    }

    @Override
    public AuthResponse loginWithFacebook(FacebookAuthRequest request) {
        FirebaseToken decodedToken = verifyFacebookToken(request);

        String email = getEmailFromToken(decodedToken);
        String name = getNameFromToken(decodedToken);

        User user = userRepository.findByEmail(email)
                .orElseGet(() -> {
                    User newUser = new User();
                    newUser.setName(name);
                    newUser.setEmail(email);
                    newUser.setPassword(null);
                    newUser.setProvider(User.AuthProvider.FACEBOOK);
                    return userRepository.save(newUser);
                });

        String jwt = jwtService.generateToken(user.getEmail());

        return new AuthResponse(
                jwt,
                user.getName(),
                user.getEmail(),
                "Đăng nhập Facebook thành công"
        );
    }

    @Override
    public AuthResponse registerWithFacebook(FacebookAuthRequest request) {
        return loginWithFacebook(request);
    }
}