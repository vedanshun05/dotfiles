package com.example.rideshare.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/rides")
@Tag(name = "Core Ride APIs", description = "Core ride management endpoints")
public class RideController {

    @GetMapping
    @Operation(summary = "Get all rides", description = "Retrieve a list of all available rides.")
    public String getRides() {
        return "List of rides";
    }
}
