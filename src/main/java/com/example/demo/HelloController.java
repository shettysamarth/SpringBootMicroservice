package com.example.demo;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

@RestController
@RequestMapping("/api")
public class HelloController {

    private static final Logger log = LoggerFactory.getLogger(HelloController.class);
    
    private final AtomicLong requestCount = new AtomicLong(0);
    private final AtomicLong errorCount = new AtomicLong(0);

    @GetMapping("/hello")
    public Map<String, String> hello() {
        long count = requestCount.incrementAndGet();
        log.info("Received request #{} to /api/hello", count);
        log.debug("Processing hello request with count: {}", count);
        return Map.of(
            "message", "Hello World",
            "requestNumber", String.valueOf(count)
        );
    }

    @GetMapping("/error-test")
    public Map<String, String> errorTest() {
        long errCount = errorCount.incrementAndGet();
        log.error("Test error triggered! Error count: {}", errCount);
        throw new ResponseStatusException(
            HttpStatus.INTERNAL_SERVER_ERROR, 
            "This is a test error for monitoring"
        );
    }

    @GetMapping("/stats")
    public Map<String, Object> stats() {
        Map<String, Object> statsMap = Map.of(
            "totalRequests", requestCount.get(),
            "totalErrors", errorCount.get(),
            "errorRate", requestCount.get() > 0 
                ? (double) errorCount.get() / requestCount.get() * 100 
                : 0.0
        );
        log.info("Stats requested: requests={}, errors={}, errorRate={}%", 
            requestCount.get(), errorCount.get(), statsMap.get("errorRate"));
        return statsMap;
    }

}

