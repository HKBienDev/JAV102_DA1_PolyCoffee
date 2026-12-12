package junit;

import static org.junit.jupiter.api.Assertions.*;

import java.math.BigDecimal;
import java.math.RoundingMode;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class LoyaltyPointTest {

    private static final BigDecimal POINT_RATE = new BigDecimal("10000");

    // Công thức quy đổi điểm theo BR-LOYALTY-01 (CheckoutController &
    // PosCheckoutController)
    private int calculateEarnedPoints(BigDecimal amount) {
        if (amount == null || amount.compareTo(BigDecimal.ZERO) <= 0) {
            return 0;
        }
        return amount.divide(POINT_RATE, 0, RoundingMode.DOWN).intValue();
    }

    @ParameterizedTest(name = "TC_JU_27: finalAmount={0} => earnedPoints={1}")
    @CsvSource({
            "-10000, 0",
            "0,      0",
            "9999,   0",
            "10000,  1",
            "49999,  4",
            "50000,  5"
    })
    void testCalculateEarnedPoints_Boundary(String finalAmount, int expectedPoints) {
        assertEquals(expectedPoints, calculateEarnedPoints(new BigDecimal(finalAmount)));
    }
}