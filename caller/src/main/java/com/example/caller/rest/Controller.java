package com.example.caller.rest;

import java.util.Map;
import java.util.logging.Logger;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.context.request.WebRequest;

@RestController
@RequestMapping("/caller")
public class Controller {

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/call")
    public String call(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
        Logger logger = Logger.getLogger(this.getClass().getName().toString());
        RestTemplate restTemplate = new RestTemplate();

        HttpHeaders headers = new HttpHeaders();

        headers.setBearerAuth(token.getToken().getTokenValue());

        HttpEntity<String> entity = new HttpEntity<>(headers);

        ResponseEntity<String> exchange = restTemplate.exchange("http://callee:9090/callee/call", HttpMethod.GET, entity, String.class);

        String body = exchange.getBody();
        if(exchange.getStatusCode().is2xxSuccessful()) {
            return body;
        }

        throw new RuntimeException(body);

        //return restTemplate.exchange("http://callee:9090/callee/call", HttpMethod.GET, entity, String.class).getBody();
    }

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/call2")
    public String call2(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
        Logger logger = Logger.getLogger(this.getClass().getName().toString());
        RestTemplate restTemplate = new RestTemplate();

        HttpHeaders headers = new HttpHeaders();

        headers.setBearerAuth(token.getToken().getTokenValue());

        HttpEntity<String> entity = new HttpEntity<>(headers);

        ResponseEntity<String> exchange = restTemplate.exchange("http://callee:9090/callee/call2", HttpMethod.GET, entity, String.class);

        String body = exchange.getBody();
        if(exchange.getStatusCode().is2xxSuccessful()) {
            return body;
        }

        throw new RuntimeException(body);

        //return restTemplate.exchange("http://callee:9090/callee/call", HttpMethod.GET, entity, String.class).getBody();
    }

    @PreAuthorize("hasAuthority('SCOPE_USER')")
    @GetMapping("/hello")
    public String sayHello(JwtAuthenticationToken token,WebRequest req,HttpHeaders h) {
        Map<String, Object> claims = token.getTokenAttributes();

        String name = claims.get("preferred_username").toString();

        return String.format("Hello %s!", name);
    }
}
