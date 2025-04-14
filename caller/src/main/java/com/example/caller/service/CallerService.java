package com.example.caller.service;

import java.util.logging.Logger;

import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

@Service
public class CallerService {

    public String callOtherService(JwtAuthenticationToken token) {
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

    public String callOtherService2(JwtAuthenticationToken token) {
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
    
}
