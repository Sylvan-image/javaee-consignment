package com.example.consignment.mapper;

import java.util.List;
import java.util.Map;

public interface StatisticsMapper {

    List<Map<String, Object>> productCountByBrand();

    List<Map<String, Object>> consignmentCountByStatus();

    List<Map<String, Object>> paymentSumByMonth();

    List<Map<String, Object>> authCountByResult();
}
