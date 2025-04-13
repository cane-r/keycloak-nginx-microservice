package com.example.callee.rest;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.lang.StackWalker.Option;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.logging.Logger;

@RestController
@RequestMapping("/callee")
public class Controller {

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/call")
    public String ping() {
        SecurityContext context = SecurityContextHolder.getContext();
        Authentication authentication = context.getAuthentication();

        String hostName = Optional.ofNullable(System.getenv("HOSTNAME")).orElse("null");
        String os = Optional.ofNullable(System.getenv("os.name")).orElse("null");

        Logger logger = Logger.getLogger(this.getClass().getName().toString());
        JwtAuthenticationToken jwtAuth = (JwtAuthenticationToken) authentication;
        Map<String, Object> claims = jwtAuth.getTokenAttributes();

        String name = claims.get("preferred_username").toString();

        Map<String, Object> realmAccess = (Map<String, Object>) claims.get("realm_access");
        List<String> roles = (List<String>) realmAccess.get("roles");

        return String.format("VM Hostname : %s, VM OS : %s , Resource owner name : %s : Scopes: %s , Roles : %s",hostName,os ,name, authentication.getAuthorities(),
                String.join(",", roles));
        //return "test";
    }

    @PreAuthorize("hasAuthority('SCOPE_USER2')")
    @GetMapping("/call2")
    public String ping2() {
        return "unauhorized";
    }
}
