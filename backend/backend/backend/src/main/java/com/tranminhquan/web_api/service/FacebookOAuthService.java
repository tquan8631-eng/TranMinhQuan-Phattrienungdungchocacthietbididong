package com.tranminhquan.web_api.service;

import com.tranminhquan.web_api.dto.AuthResponse;
import com.tranminhquan.web_api.dto.FacebookAuthRequest;

public interface FacebookOAuthService {

    AuthResponse registerWithFacebook(FacebookAuthRequest request);
    AuthResponse loginWithFacebook(FacebookAuthRequest request);
}