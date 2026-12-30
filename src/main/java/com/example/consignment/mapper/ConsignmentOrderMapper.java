package com.example.consignment.mapper;

import com.example.consignment.entity.ConsignmentOrder;
import com.example.consignment.entity.ConsignmentQuery;
import org.apache.ibatis.annotations.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public interface ConsignmentOrderMapper {

    List<ConsignmentOrder> selectByCondition(ConsignmentQuery query);

    ConsignmentOrder selectById(Long id);

    int insert(ConsignmentOrder order);

    int update(ConsignmentOrder order);

    /**
     * 带旧状态条件的乐观更新：并发下只有一个请求能成功，返回 0 表示状态已被他人改变。
     */
    int updateStatus(@Param("id") Long id,
                     @Param("status") Integer status,
                     @Param("receiveTime") LocalDateTime receiveTime,
                     @Param("expectedStatus") Integer expectedStatus);

    /** 管理员登记回寄单号：仅已退回(6)或假货待退回(4)的单可填，4 会顺带完成退回。 */
    int setReturnTracking(@Param("id") Long id, @Param("trackingNo") String trackingNo);

    /** 平台估价：鉴定师给价（0 待审核）、管理员审核（1 通过 / 2 驳回）。 */
    int setAppraisal(@Param("id") Long id, @Param("price") BigDecimal price,
                     @Param("appraiserId") Long appraiserId);

    /** 管理员直接定价：写入金额与指定鉴定师，状态直接置 1 已通过，可重复修改。 */
    int adminSetAppraisal(@Param("id") Long id, @Param("price") BigDecimal price,
                          @Param("appraiserId") Long appraiserId);

    int reviewAppraisal(@Param("id") Long id, @Param("status") int status);

    List<Map<String, Object>> listAppraisals();

    int logicalDelete(Long id);
}
