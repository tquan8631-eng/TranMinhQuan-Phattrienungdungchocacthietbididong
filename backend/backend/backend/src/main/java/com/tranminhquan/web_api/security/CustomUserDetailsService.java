package com.tranminhquan.web_api.security;

import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.tranminhquan.web_api.entity.User;
import com.tranminhquan.web_api.repository.UserRepository;

import java.util.Collections;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));

        String password = user.getPassword();
        if (password == null || password.isBlank()) {
            // Tài khoản Google/Facebook không đăng nhập bằng mật khẩu local.
            // Giá trị này chỉ để Spring Security tạo UserDetails khi kiểm tra JWT.
            password = "{noop}SOCIAL_LOGIN_USER";
        }

        return new org.springframework.security.core.userdetails.User(
                user.getEmail(),
                password,
                Collections.emptyList()
        );
    }
}
