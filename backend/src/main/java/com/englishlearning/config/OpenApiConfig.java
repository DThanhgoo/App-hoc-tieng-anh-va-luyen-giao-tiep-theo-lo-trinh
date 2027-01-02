package com.englishlearning.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class OpenApiConfig {
    @Bean
    OpenAPI roadmapApi() {
        return new OpenAPI().info(new Info().title("English Roadmap API").version("v1"))
                .schemaRequirement("firebase", new SecurityScheme().type(SecurityScheme.Type.HTTP)
                        .scheme("bearer").bearerFormat("Firebase ID token"))
                .addSecurityItem(new SecurityRequirement().addList("firebase"));
    }

    @Bean
    OpenApiCustomizer publicHealth() {
        return api -> {
            var health = api.getPaths().get("/api/v1/health");
            if (health != null) {
                health.getGet().setSecurity(List.of());
            }
        };
    }
}
