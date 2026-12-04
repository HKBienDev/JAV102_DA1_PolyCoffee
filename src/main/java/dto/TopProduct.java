package dto;

import java.math.BigDecimal;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TopProduct {
    private int productId;
    private String productName;
    private int totalQuantity;
    private BigDecimal totalRevenue;
}