package com.example.consignment.mapper;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface ConsignmentOrderMapper {

    List<ConsignmentOrder> selectByCondition(ConsignmentQuery query);

    ConsignmentOrder selectById(Long id);

    int insert(ConsignmentOrder order);

    int update(ConsignmentOrder order);

    int updateStatus(@Param("id") Long id, @Param("status") Integer status, @Param("receiveTime") LocalDateTime receiveTime);

    int logicalDelete(Long id);
}
