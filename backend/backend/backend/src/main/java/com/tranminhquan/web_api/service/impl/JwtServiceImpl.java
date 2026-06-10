package com.tranminhquan.web_api.service.impl;

import lombok.RequiredArgsConstructor;

import org.springframework.stereotype.Service;

import com.tranminhquan.web_api.service.JwtService;
import com.tranminhquan.web_api.utils.JwtUtils;

@Service
@RequiredArgsConstructor
public class JwtServiceImpl implements JwtService {

    private final JwtUtils jwtUtils;

    @Override
    public String generateToken(String email) {

        return jwtUtils.generateToken(email);
    }
}