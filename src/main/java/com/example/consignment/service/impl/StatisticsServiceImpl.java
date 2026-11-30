package com.example.consignment.service.impl;

import com.example.consignment.mapper.StatisticsMapper;
import com.example.consignment.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;

@Service
public class StatisticsServiceImpl implements StatisticsService {

    private final StatisticsMapper statisticsMapper;

    @Autowired
    public StatisticsServiceImpl(StatisticsMapper statisticsMapper) {
        this.statisticsMapper = statisticsMapper;
    }

    @Override
    public Map<String, Object> overview() {
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("productByBrand", statisticsMapper.productCountByBrand());
        data.put("consignmentByStatus", statisticsMapper.consignmentCountByStatus());
        data.put("paymentByMonth", statisticsMapper.paymentSumByMonth());
        data.put("authByResult", statisticsMapper.authCountByResult());
        return data;
    }
}
