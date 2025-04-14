package com.example.caller.rest;

import java.util.logging.Logger;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/public")
public class PublicController {

    @GetMapping("/hello")
    public String say() {
        Logger logger = Logger.getLogger(this.getClass().getName().toString());
        return "hello unauthenticated";
    }
    
}
