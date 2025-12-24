package com.example.rideshare.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/analytics")
@Tag(name = "Core Analytics APIs", description = "Core analytics endpoints")
public class AnalyticsController {

    @GetMapping("/overview")
    @Operation(summary = "Get analytics overview", description = "Retrieve general analytics data.")
    public String getOverview() {
        return "Analytics overview";
    }
}
