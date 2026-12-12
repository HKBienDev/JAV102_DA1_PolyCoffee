package junit;

import static org.junit.jupiter.api.Assertions.*;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import DAO.VoucherDAO;
import entity.User;
import entity.Voucher;

class VoucherDAOTest {

    private VoucherDAO voucherDAO;

    @BeforeEach
    void setUp() {
        voucherDAO = new VoucherDAO();
    }

    private Voucher validVoucher() {
        return Voucher.builder()
                .id(1)
                .code("SALE10")
                .discountType("PERCENT")
                .discountValue(new BigDecimal("10"))
                .maxDiscountAmount(new BigDecimal("50000"))
                .minOrderValue(new BigDecimal("50000"))
                .pointsRequired(0)
                .usageLimit(10)
                .usedCount(0)
                .startDate(Date.valueOf(LocalDate.now().minusDays(1)))
                .expiryDate(Date.valueOf(LocalDate.now().plusDays(1)))
                .active(true)
                .build();
    }

    @Test
    @DisplayName("TC_JU_01: Validate voucher null")
    void testValidateVoucher_Null() {
        assertEquals("Mã voucher không tồn tại.",
                voucherDAO.validateVoucher(null, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_02: Validate voucher tạm ngưng (active = false)")
    void testValidateVoucher_Inactive() {
        Voucher v = validVoucher();
        v.setActive(false);
        assertEquals("Mã voucher này đã tạm ngưng áp dụng.",
                voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_03: Voucher chưa đến ngày bắt đầu (startDate = today + 1)")
    void testValidateVoucher_NotStarted() {
        Voucher v = validVoucher();
        v.setStartDate(Date.valueOf(LocalDate.now().plusDays(1)));
        assertEquals("Mã voucher chưa đến ngày bắt đầu sử dụng.",
                voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_04: Voucher đã hết hạn (expiryDate = today - 1)")
    void testValidateVoucher_Expired() {
        Voucher v = validVoucher();
        v.setExpiryDate(Date.valueOf(LocalDate.now().minusDays(1)));
        assertEquals("Mã voucher đã hết hạn sử dụng.",
                voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_05: Voucher đúng ngày biên startDate = expiryDate = today")
    void testValidateVoucher_ExactTodayBoundary() {
        Voucher v = validVoucher();
        Date today = Date.valueOf(LocalDate.now());
        v.setStartDate(today);
        v.setExpiryDate(today);
        v.setMinOrderValue(BigDecimal.ZERO);
        assertNull(voucherDAO.validateVoucher(v, new BigDecimal("50000"), null));
    }

    @Test
    @DisplayName("TC_JU_06: Voucher hết lượt sử dụng (usedCount == usageLimit)")
    void testValidateVoucher_UsageLimitReached() {
        Voucher v = validVoucher();
        v.setUsageLimit(10);
        v.setUsedCount(10);
        assertEquals("Mã voucher đã hết lượt sử dụng.",
                voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_07: Voucher còn đúng 1 lượt (usedCount = usageLimit - 1)")
    void testValidateVoucher_OneUsageLeft() {
        Voucher v = validVoucher();
        v.setUsageLimit(10);
        v.setUsedCount(9);
        assertNull(voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_08: Đơn chưa đạt giá trị tối thiểu (minOrderValue - 1)")
    void testValidateVoucher_BelowMinOrderValue() {
        Voucher v = validVoucher();
        v.setMinOrderValue(new BigDecimal("50000"));
        String err = voucherDAO.validateVoucher(v, new BigDecimal("49999"), null);
        assertNotNull(err);
        assertTrue(err.contains("50000đ"));
    }

    @Test
    @DisplayName("TC_JU_09: Đơn đạt đúng giá trị tối thiểu (totalAmount == minOrderValue)")
    void testValidateVoucher_ExactMinOrderValue() {
        Voucher v = validVoucher();
        v.setMinOrderValue(new BigDecimal("50000"));
        assertNull(voucherDAO.validateVoucher(v, new BigDecimal("50000"), null));
    }

    @Test
    @DisplayName("TC_JU_10: Voucher đổi điểm nhưng khách là Guest (member = null)")
    void testValidateVoucher_PointsRequired_Guest() {
        Voucher v = validVoucher();
        v.setPointsRequired(10);
        assertEquals("Mã voucher đổi điểm chỉ áp dụng cho Khách hàng thành viên.",
                voucherDAO.validateVoucher(v, new BigDecimal("100000"), null));
    }

    @Test
    @DisplayName("TC_JU_11: Thành viên thiếu điểm (loyaltyPoints = pointsRequired - 1)")
    void testValidateVoucher_NotEnoughPoints() {
        Voucher v = validVoucher();
        v.setPointsRequired(10);
        User member = User.builder().id(1).loyaltyPoints(9).build();
        String err = voucherDAO.validateVoucher(v, new BigDecimal("100000"), member);
        assertNotNull(err);
        assertTrue(err.contains("cần 10 điểm"));
    }

    @Test
    @DisplayName("TC_JU_12: Thành viên đủ đúng điểm (loyaltyPoints == pointsRequired)")
    void testValidateVoucher_ExactPoints() {
        Voucher v = validVoucher();
        v.setPointsRequired(10);
        User member = User.builder().id(1).loyaltyPoints(10).build();
        assertNull(voucherDAO.validateVoucher(v, new BigDecimal("100000"), member));
    }

    @Test
    @DisplayName("TC_JU_13: calculateDiscount khi voucher null hoặc totalAmount <= 0")
    void testCalculateDiscount_NullOrNonPositive() {
        assertEquals(BigDecimal.ZERO, voucherDAO.calculateDiscount(null, new BigDecimal("100000")));
        assertEquals(BigDecimal.ZERO, voucherDAO.calculateDiscount(validVoucher(), BigDecimal.ZERO));
        assertEquals(BigDecimal.ZERO, voucherDAO.calculateDiscount(validVoucher(), new BigDecimal("-10000")));
    }

    @ParameterizedTest(name = "TC_JU_14-18: type={0}, value={1}, max={2}, total={3} => expected={4}")
    @CsvSource({
            "PERCENT, 10, 50000, 100000, 10000", // TC_JU_14: PERCENT dưới trần
            "PERCENT, 20, 30000, 200000, 30000", // TC_JU_15: PERCENT vượt trần maxDiscount
            "PERCENT, 15, 0,      33333,  4999", // TC_JU_16: PERCENT làm tròn xuống
            "FIXED,   25000, 0,   80000, 25000", // TC_JU_17: FIXED nhỏ hơn totalAmount
            "FIXED,   50000, 0,   35000, 35000" // TC_JU_18: FIXED lớn hơn totalAmount
    })
    void testCalculateDiscount_Parameterized(String type, String value, String maxDiscount,
            String total, String expected) {
        Voucher v = Voucher.builder()
                .discountType(type)
                .discountValue(new BigDecimal(value))
                .maxDiscountAmount(new BigDecimal(maxDiscount))
                .build();
        assertEquals(0, new BigDecimal(expected)
                .compareTo(voucherDAO.calculateDiscount(v, new BigDecimal(total))));
    }
}