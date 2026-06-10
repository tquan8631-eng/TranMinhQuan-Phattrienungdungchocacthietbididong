package com.tranminhquan.web_api.service;

import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.GoogleAuthRequest;

public interface GoogleOAuthService {

    AuthResponse loginWithGoogle(
            GoogleAuthRequest request
    );

}