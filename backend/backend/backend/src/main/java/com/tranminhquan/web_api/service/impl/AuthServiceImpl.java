package com.tranminhquan.web_api.service.impl;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.GoogleAuthRequest;
import com.tranminhquan.web_api.dto.LoginRequest;
import com.tranminhquan.web_api.dto.RegisterRequest;
import com.tranminhquan.web_api.entity.User;
import com.tranminhquan.web_api.repository.UserRepository;
import com.tranminhquan.web_api.service.AuthService;
import com.tranminhquan.web_api.service.JwtService;

import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final BCryptPasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;

    @Override
    public AuthResponse register(RegisterRequest request) {

        if (request == null
                || request.getName() == null || request.getName().isBlank()
                || request.getEmail() == null || request.getEmail().isBlank()
                || request.getPassword() == null || request.getPassword().isBlank()) {
            throw new RuntimeException("Vui lòng nhập đầy đủ thông tin");
        }

        String email = request.getEmail().trim().toLowerCase();

        if (userRepository.existsByEmail(email)) {
            throw new RuntimeException("Email đã được đăng ký");
        }

        User user = new User();
        user.setName(request.getName().trim());
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setProvider(User.AuthProvider.LOCAL);

        userRepository.save(user);

        return new AuthResponse(
                null,
                user.getName(),
                user.getEmail(),
                "Đăng ký thành công"
        );
    }

    @Override
    public AuthResponse login(LoginRequest request) {

        if (request == null
                || request.getEmail() == null || request.getEmail().isBlank()
                || request.getPassword() == null || request.getPassword().isBlank()) {
            throw new RuntimeException("Vui lòng nhập email và mật khẩu");
        }

        String email = request.getEmail().trim().toLowerCase();

        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        email,
                        request.getPassword()
                )
        );

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("Tài khoản không tồn tại"));

        String token = jwtService.generateToken(user.getEmail());

        return new AuthResponse(
                token,
                user.getName(),
                user.getEmail(),
                "Đăng nhập thành công"
        );
    }

    @Override
    public AuthResponse googleRegister(GoogleAuthRequest request) {
        try {
            if (request == null || request.getIdToken() == null || request.getIdToken().isBlank()) {
                throw new RuntimeException("Google idToken is required");
            }

            FirebaseToken decodedToken = FirebaseAuth.getInstance()
                    .verifyIdToken(request.getIdToken());

            String email = decodedToken.getEmail();

            if (email == null || email.isBlank()) {
                throw new RuntimeException("Không lấy được email từ Google");
            }

            email = email.trim().toLowerCase();

            if (userRepository.existsByEmail(email)) {
                throw new RuntimeException("Tài khoản Google này đã được đăng ký");
            }

            String name = decodedToken.getName();
            if (name == null || name.isBlank()) {
                name = email.split("@")[0];
            }

            User user = new User();
            user.setName(name);
            user.setEmail(email);
            user.setPassword(null);
            user.setProvider(User.AuthProvider.GOOGLE);

            userRepository.save(user);

            return new AuthResponse(
                    null,
                    user.getName(),
                    user.getEmail(),
                    "Đăng ký Google thành công"
            );

        } catch (Exception e) {
            throw new RuntimeException(e.getMessage());
        }
    }

    @Override
    public AuthResponse googleLogin(GoogleAuthRequest request) {
        try {
            if (request == null || request.getIdToken() == null || request.getIdToken().isBlank()) {
                throw new RuntimeException("Google idToken is required");
            }

            FirebaseToken decodedToken = FirebaseAuth.getInstance()
                    .verifyIdToken(request.getIdToken());

            String email = decodedToken.getEmail();

            if (email == null || email.isBlank()) {
                throw new RuntimeException("Không lấy được email từ Google");
            }

            email = email.trim().toLowerCase();

            User user = userRepository.findByEmail(email)
                    .orElseThrow(() -> new RuntimeException("Tài khoản Google này chưa đăng ký"));

            if (user.getProvider() != User.AuthProvider.GOOGLE) {
                throw new RuntimeException("Email này đã được đăng ký bằng phương thức khác");
            }

            String token = jwtService.generateToken(user.getEmail());

            return new AuthResponse(
                    token,
                    user.getName(),
                    user.getEmail(),
                    "Đăng nhập Google thành công"
            );

        } catch (Exception e) {
            throw new RuntimeException(e.getMessage());
        }
    }
}