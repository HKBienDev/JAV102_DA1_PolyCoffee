package junit;

import static org.junit.jupiter.api.Assertions.*;

import java.math.BigDecimal;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import DAO.CartDAO;
import DAO.CartItemDAO;

class CartDAOTest {

    private CartDAO cart;

    @BeforeEach
    void setUp() {
        cart = new CartDAO();
    }

    private CartItemDAO createItem(int sizeId, int qty, String price, String sugar, String ice) {
        return new CartItemDAO(sizeId, qty, price != null ? new BigDecimal(price) : null,
                sugar, ice, 1, "Cà phê sữa", "img.jpg", "M");
    }

    @Test
    @DisplayName("TC_JU_19: Tính thành tiền 1 dòng giỏ hàng hợp lệ")
    void testCartItemSubtotal_Valid() {
        CartItemDAO item = createItem(1, 3, "35000", "100%", "100%");
        assertEquals(0, new BigDecimal("105000").compareTo(item.getSubtotal()));
    }

    @Test
    @DisplayName("TC_JU_20: Tính thành tiền khi unitPrice = null")
    void testCartItemSubtotal_NullPrice() {
        CartItemDAO item = createItem(1, 2, null, "100%", "100%");
        assertEquals(BigDecimal.ZERO, item.getSubtotal());
    }

    @Test
    @DisplayName("TC_JU_21: Thêm món mới vào giỏ hàng rỗng")
    void testAddItem_New() {
        cart.addItem(createItem(1, 2, "35000", "100%", "100%"));
        assertEquals(1, cart.getItems().size());
        assertEquals(2, cart.getTotalQuantity());
        assertEquals(0, new BigDecimal("70000").compareTo(cart.getTotalAmount()));
    }

    @Test
    @DisplayName("TC_JU_22: Thêm món trùng size + đường + đá -> cộng dồn số lượng")
    void testAddItem_DuplicateMergesQuantity() {
        cart.addItem(createItem(1, 1, "35000", "50%", "100%"));
        cart.addItem(createItem(1, 2, "35000", "50%", "100%"));
        assertEquals(1, cart.getItems().size());
        assertEquals(3, cart.getItems().get(0).getQuantity());
    }

    @Test
    @DisplayName("TC_JU_23: Thêm món cùng size nhưng khác mức đường -> tách dòng mới")
    void testAddItem_DifferentSugarAddsNewLine() {
        cart.addItem(createItem(1, 1, "35000", "100%", "100%"));
        cart.addItem(createItem(1, 1, "35000", "50%", "100%"));
        assertEquals(2, cart.getItems().size());
        assertEquals(2, cart.getTotalQuantity());
    }

    @Test
    @DisplayName("TC_JU_24: Cập nhật số lượng món > 0")
    void testUpdateItem_PositiveQuantity() {
        cart.addItem(createItem(1, 1, "35000", "100%", "100%"));
        cart.updateItem(1, "100%", "100%", 5);
        assertEquals(5, cart.getTotalQuantity());
        assertEquals(0, new BigDecimal("175000").compareTo(cart.getTotalAmount()));
    }

    @ParameterizedTest(name = "TC_JU_25: Cập nhật số lượng về {0} -> tự động xóa dòng")
    @ValueSource(ints = { 0, -1, -5 })
    void testUpdateItem_ZeroOrNegativeRemovesItem(int newQty) {
        cart.addItem(createItem(1, 2, "35000", "100%", "100%"));
        cart.updateItem(1, "100%", "100%", newQty);
        assertTrue(cart.isEmpty());
    }

    @Test
    @DisplayName("TC_JU_26: Xóa 1 dòng (removeItem) và xóa toàn bộ giỏ (clear)")
    void testRemoveItemAndClear() {
        cart.addItem(createItem(1, 1, "30000", "100%", "100%"));
        cart.addItem(createItem(2, 1, "40000", "70%", "70%"));

        cart.removeItem(1, "100%", "100%");
        assertEquals(1, cart.getItems().size());

        cart.clear();
        assertTrue(cart.isEmpty());
        assertEquals(BigDecimal.ZERO, cart.getTotalAmount());
    }
}