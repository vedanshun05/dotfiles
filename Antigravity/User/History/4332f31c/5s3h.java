package com.example.rideshare.controller;

import com.example.rideshare.dto.LoginRequest;
import com.example.rideshare.dto.RegisterRequest;
import com.example.rideshare.model.User;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/auth")
@Tag(name = "Authentication APIs", description = "User registration and login endpoints")
public class AuthController {

    @PostMapping("/register")
    @Operation(summary = "Register a new user", description = "Register a new user or driver. Returns the created user with ID.")
    public User register(@RequestBody RegisterRequest request) {
        User user = new User();
        user.setId(UUID.randomUUID().toString());
        user.setUsername(request.username);
        return user;
    }

    @PostMapping("/login")
    @Operation(summary = "Login user", description = "Authenticate user and receive JWT token. Returns token, role, and username.")
    public Map<String, String> login(@RequestBody LoginRequest request) {
        Map<String, String> response = new HashMap<>();
        response.put("token", "dummy-jwt-token");
        response.put("username", request.username);
        return response;
    }
}
