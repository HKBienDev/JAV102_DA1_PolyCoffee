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
public class OrderItemDetail {
    private String productName;
    private String size;
    private int quantity;
    private BigDecimal unitPrice;
    private BigDecimal subtotal;
    private String sugarLevel;
    private String iceLevel;
}