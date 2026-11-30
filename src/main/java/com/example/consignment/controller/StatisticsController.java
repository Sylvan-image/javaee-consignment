package com.example.consignment.controller;

import com.example.consignment.common.Result;
import com.example.consignment.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.Map;

@Controller
@RequestMapping("/statistics")
public class StatisticsController {

    private final StatisticsService statisticsService;

    @Autowired
    public StatisticsController(StatisticsService statisticsService) {
        this.statisticsService = statisticsService;
    }

    @GetMapping("/index")
    public String index(Model model) {
        model.addAttribute("data", statisticsService.overview());
        return "statistics";
    }

    @GetMapping("/api/overview")
    @ResponseBody
    public Result<Map<String, Object>> apiOverview() {
        return Result.ok(statisticsService.overview());
    }
}
