package com.tranminhquan.web_api.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "users")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Tên người dùng
    @Column(nullable = false)
    private String name;

    // Email dùng để đăng nhập, không được trùng
    @Column(unique = true, nullable = false)
    private String email;

    // Mật khẩu: chỉ dùng cho tài khoản LOCAL
    // Google/Facebook có thể để null hoặc ""
    private String password;

    // Loại tài khoản: LOCAL, GOOGLE, FACEBOOK
    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AuthProvider provider;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    public enum AuthProvider {
        LOCAL,
        GOOGLE,
        FACEBOOK
    }
}