package com.example.consignment.common;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;

@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(Exception.class)
    public Object handle(Exception ex, HttpServletRequest request) {
        log.error("request failed: {} {}", request.getMethod(), request.getRequestURI(), ex);
        String uri = request.getRequestURI();
        if (uri != null && uri.contains("/api/")) {
            return Result.fail(ex.getClass().getSimpleName() + ": " + ex.getMessage());
        }
        ModelAndView mv = new ModelAndView("error");
        mv.addObject("ex", ex);
        return mv;
    }
}
