package com.example.caller.rest;

import java.util.Map;
import java.util.Optional;
import java.util.logging.Logger;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.context.request.WebRequest;

import com.example.caller.service.CallerService;

@RestController
@RequestMapping("/caller")
public class Controller {

    private final CallerService service;

    public Controller(CallerService service) {
        this.service = service;
    }

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/call")
    public String call(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
        return service.callOtherService(token);
    }

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/call2")
    public String call2(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
       return service.callOtherService2(token);
    }

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/hello")
    public String sayHello(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
        Map<String, Object> claims = token.getTokenAttributes();

        String name = Optional.ofNullable(claims.get("preferred_username").toString()).orElse("null");

        return String.format("Hello %s!", name);
    }
}
