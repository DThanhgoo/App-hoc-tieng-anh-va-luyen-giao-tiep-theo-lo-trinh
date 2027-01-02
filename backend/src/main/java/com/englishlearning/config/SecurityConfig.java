package com.englishlearning.config;

import com.englishlearning.security.FirebaseAuthFilter;
import com.google.firebase.auth.FirebaseAuth;

import jakarta.servlet.DispatcherType;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(
            HttpSecurity http,
            FirebaseAuth firebaseAuth
    ) throws Exception {

        http
            .csrf(AbstractHttpConfigurer::disable)
            .formLogin(AbstractHttpConfigurer::disable)
            .httpBasic(AbstractHttpConfigurer::disable)
            .logout(AbstractHttpConfigurer::disable)
            .requestCache(AbstractHttpConfigurer::disable)

            .sessionManagement(session ->
                session.sessionCreationPolicy(
                    SessionCreationPolicy.STATELESS
                )
            )

            .authorizeHttpRequests(auth -> auth
                .dispatcherTypeMatchers(
                    DispatcherType.ERROR
                ).permitAll()
                .requestMatchers(
                    HttpMethod.GET,
                    "/api/v1/health",
                    "/v3/api-docs",
                    "/v3/api-docs/**",
                    "/swagger-ui.html",
                    "/swagger-ui/**"
                ).permitAll()
                .anyRequest().authenticated()
            )

            .exceptionHandling(exception -> exception
                .authenticationEntryPoint((request, response, error) ->
                    FirebaseAuthFilter.writeError(
                        response,
                        401,
                        "UNAUTHORIZED",
                        "Vui lòng đăng nhập"
                    )
                )
                .accessDeniedHandler((request, response, error) ->
                    FirebaseAuthFilter.writeError(
                        response,
                        403,
                        "FORBIDDEN",
                        "Bạn không có quyền truy cập"
                    )
                )
            )

            .addFilterBefore(
                new FirebaseAuthFilter(firebaseAuth),
                UsernamePasswordAuthenticationFilter.class
            );

        return http.build();
    }
}
