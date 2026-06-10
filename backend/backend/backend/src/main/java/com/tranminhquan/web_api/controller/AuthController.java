package com.tranminhquan.web_api.controller;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.FacebookAuthRequest;
import com.tranminhquan.web_api.dto.LoginRequest;
import com.tranminhquan.web_api.dto.RegisterRequest;
import com.tranminhquan.web_api.entity.User;
import com.tranminhquan.web_api.repository.UserRepository;
import com.tranminhquan.web_api.service.AuthService;
import com.tranminhquan.web_api.service.FacebookOAuthService;
import com.tranminhquan.web_api.service.JwtService;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@CrossOrigin("*")
public class AuthController {

    private final AuthService authService;
    private final FacebookOAuthService facebookOAuthService;
    private final UserRepository userRepository;
    private final JwtService jwtService;

    // =========================
    // REGISTER LOCAL
    // =========================
    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(@RequestBody RegisterRequest request) {
        return ResponseEntity.ok(authService.register(request));
    }

    // =========================
    // LOGIN LOCAL
    // =========================
    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(@RequestBody LoginRequest request) {
        return ResponseEntity.ok(authService.login(request));
    }

    // =========================
    // TEST
    // =========================
    @GetMapping("/ping")
    public String ping() {
        return "JAVA OK";
    }

    @GetMapping("/db-test")
    public String dbTest() {
        return userRepository.count() + " users in DB";
    }

    // =========================
    // GOOGLE REGISTER
    // Chỉ dùng ở trang SIGN UP
    // Nếu chưa có tài khoản thì lưu vào DB
    // Nếu có rồi thì báo đã tồn tại
    // =========================
    @PostMapping("/google-register")
    public ResponseEntity<?> googleRegister(@RequestBody Map<String, String> body) {
        try {
            String idToken = body.get("idToken");

            if (idToken == null || idToken.isBlank()) {
                return ResponseEntity.badRequest().body("Google token không hợp lệ");
            }

            FirebaseToken decodedToken = FirebaseAuth.getInstance().verifyIdToken(idToken);

            String email = decodedToken.getEmail();
            String name = decodedToken.getName();

            if (email == null || email.isBlank()) {
                return ResponseEntity.badRequest().body("Không lấy được email từ Google");
            }

            if (userRepository.existsByEmail(email)) {
                return ResponseEntity.badRequest().body("Tài khoản Google này đã được đăng ký");
            }

            User user = new User();
            user.setEmail(email);
            user.setName(name != null && !name.isBlank() ? name : email);
            user.setPassword(null);

            // Nếu User.java của bạn dùng enum AuthProvider
            user.setProvider(User.AuthProvider.GOOGLE);

            userRepository.save(user);

            return ResponseEntity.ok(Map.of(
                    "email", email,
                    "name", user.getName(),
                    "message", "Đăng ký Google thành công"
            ));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(e.getMessage());
        }
    }

    // =========================
    // GOOGLE LOGIN
    // Chỉ dùng ở trang LOGIN
    // Không được tự tạo user
    // Nếu email chưa có trong DB thì báo chưa đăng ký
    // =========================
    @PostMapping("/google-login")
    public ResponseEntity<?> googleLogin(@RequestBody Map<String, String> body) {
        try {
            String idToken = body.get("idToken");

            if (idToken == null || idToken.isBlank()) {
                return ResponseEntity.badRequest().body("Google token không hợp lệ");
            }

            FirebaseToken decodedToken = FirebaseAuth.getInstance().verifyIdToken(idToken);

            String email = decodedToken.getEmail();

            if (email == null || email.isBlank()) {
                return ResponseEntity.badRequest().body("Không lấy được email từ Google");
            }

            User user = userRepository.findByEmail(email)
                    .orElse(null);

            if (user == null) {
                return ResponseEntity.status(401).body("Tài khoản Google này chưa đăng ký. Vui lòng qua Sign up.");
            }

            String jwt = jwtService.generateToken(user.getEmail());

            return ResponseEntity.ok(Map.of(
                    "token", jwt,
                    "email", user.getEmail(),
                    "name", user.getName(),
                    "message", "Đăng nhập Google thành công"
            ));

        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(e.getMessage());
        }
    }

    // =========================
    // FACEBOOK LOGIN
    // =========================
    // =========================
// FACEBOOK REGISTER
// Chỉ dùng ở trang SIGN UP
// Nếu chưa có tài khoản thì lưu vào DB
// Nếu có rồi thì báo đã tồn tại
// =========================
    @PostMapping("/facebook-register")
    public ResponseEntity<?> facebookRegister(@RequestBody FacebookAuthRequest request) {
        try {
            AuthResponse response = facebookOAuthService.registerWithFacebook(request);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(e.getMessage());
        }
    }

    // =========================
    // FACEBOOK LOGIN
    // Chỉ dùng ở trang LOGIN
    // Không được tự tạo user
    // Nếu email chưa có trong DB thì báo chưa đăng ký
    // =========================
    @PostMapping("/facebook-login")
    public ResponseEntity<?> facebookLogin(@RequestBody FacebookAuthRequest request) {
        try {
            AuthResponse response = facebookOAuthService.loginWithFacebook(request);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body(e.getMessage());
        }
    }
}