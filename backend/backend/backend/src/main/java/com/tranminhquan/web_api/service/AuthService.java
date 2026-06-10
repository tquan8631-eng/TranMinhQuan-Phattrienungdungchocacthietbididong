package com.tranminhquan.web_api.service;

import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.GoogleAuthRequest;
import com.tranminhquan.web_api.dto.LoginRequest;
import com.tranminhquan.web_api.dto.RegisterRequest;

public interface AuthService {

    AuthResponse register(RegisterRequest request);

    AuthResponse login(LoginRequest request);

    AuthResponse googleRegister(GoogleAuthRequest request);

    AuthResponse googleLogin(GoogleAuthRequest request);
}