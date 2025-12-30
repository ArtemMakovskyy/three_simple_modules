package com.store.application.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/application")
public class ApplicationTestController {

    @GetMapping("/test")
    public String hello(){
        return "Application Test";
    }
}
