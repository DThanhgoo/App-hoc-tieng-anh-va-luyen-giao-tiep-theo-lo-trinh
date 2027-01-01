package com.englishlearning.security;

import com.google.firebase.auth.AuthErrorCode;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.FirebaseToken;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.security.authentication
        .UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

public class FirebaseAuthFilter extends OncePerRequestFilter {

    private final FirebaseAuth firebaseAuth;

    public FirebaseAuthFilter(FirebaseAuth firebaseAuth) {
        this.firebaseAuth = firebaseAuth;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return "GET".equals(request.getMethod())
                && "/api/v1/health".equals(request.getServletPath());
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {

        String header = request.getHeader("Authorization");

        if (header == null) {
            filterChain.doFilter(request, response);
            return;
        }

        if (!header.regionMatches(true, 0, "Bearer ", 0, 7)) {
            unauthorized(response);
            return;
        }

        String token = header.substring(7).strip();

        if (token.isEmpty()) {
            unauthorized(response);
            return;
        }

        FirebaseToken decodedToken;

        try {
            decodedToken = firebaseAuth.verifyIdToken(token, true);

        } catch (IllegalArgumentException exception) {

            SecurityContextHolder.clearContext();
            unauthorized(response);
            return;

        } catch (FirebaseAuthException exception) {

            SecurityContextHolder.clearContext();

            AuthErrorCode code = exception.getAuthErrorCode();

            if (code == AuthErrorCode.INVALID_ID_TOKEN
                    || code == AuthErrorCode.EXPIRED_ID_TOKEN
                    || code == AuthErrorCode.REVOKED_ID_TOKEN
                    || code == AuthErrorCode.USER_DISABLED
                    || code == AuthErrorCode.USER_NOT_FOUND) {

                unauthorized(response);

            } else {

                writeError(
                        response,
                        503,
                        "AUTH_SERVICE_UNAVAILABLE",
                        "Dịch vụ xác thực tạm thời không khả dụng"
                );
            }

            return;
        }

        FirebasePrincipal principal = new FirebasePrincipal(
                decodedToken.getUid(),
                decodedToken.getEmail(),
                decodedToken.getName()
        );

        var authentication =
                UsernamePasswordAuthenticationToken.authenticated(
                        principal,
                        null,
                        List.of()
                );

        var context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(authentication);

        SecurityContextHolder.setContext(context);

        filterChain.doFilter(request, response);
    }

    private void unauthorized(
            HttpServletResponse response
    ) throws IOException {

        writeError(
                response,
                401,
                "UNAUTHORIZED",
                "Phiên đăng nhập không hợp lệ"
        );
    }

    public static void writeError(
            HttpServletResponse response,
            int status,
            String code,
            String message
    ) throws IOException {

        response.setStatus(status);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        response.getWriter().write(
                """
                {"code":"%s","message":"%s"}
                """.formatted(code, message)
        );
    }
}