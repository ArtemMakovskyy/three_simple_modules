package com.store.common.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/common")
public class CommonTestController {

    @GetMapping("/test")
    public String hello(){
        return "CommonTestController Test";
    }
}
