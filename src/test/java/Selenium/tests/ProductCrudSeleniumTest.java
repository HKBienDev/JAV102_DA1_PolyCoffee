package Selenium.tests;

import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.Duration;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestMethodOrder;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import Selenium.pages.LoginPage;
import Selenium.pages.ProductManagePage;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class ProductCrudSeleniumTest extends BaseSeleniumTest {

    private static final String ADMIN_USER = "PolyAdmin";
    private static final String ADMIN_PASS = "112009";
    private static final String TEST_PRODUCT = "Selenium Coffee Test";
    private static final String UPDATED_PRODUCT = "Selenium Coffee Updated";

    private ProductManagePage loginAsAdminAndOpenProductManage() {
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, ADMIN_PASS);
        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(ExpectedConditions.urlContains("/admin/dashboard"));
        ProductManagePage page = new ProductManagePage(driver);
        page.open(BASE_URL);
        return page;
    }

    @Test
    @Order(1)
    @DisplayName("TC_SE_08: Admin thêm sản phẩm mới thành công")
    void testCreateProduct() {
        test = extent.createTest("TC_SE_08: Thêm sản phẩm mới");
        ProductManagePage page = loginAsAdminAndOpenProductManage();
        page.createProduct(1, TEST_PRODUCT, "45000", "Sản phẩm test Selenium");

        assertTrue(page.getSuccessMessage().contains("thành công"));
        assertTrue(page.isProductInTable(TEST_PRODUCT));
        test.pass("Thêm sản phẩm thành công").addScreenCaptureFromPath(takeScreenshot("TC_SE_08_create_product"));
    }

    @Test
    @Order(2)
    @DisplayName("TC_SE_11: Admin tìm kiếm sản phẩm theo từ khóa")
    void testSearchProduct() {
        test = extent.createTest("TC_SE_11: Tìm kiếm sản phẩm");
        ProductManagePage page = loginAsAdminAndOpenProductManage();
        page.searchProduct(TEST_PRODUCT);

        assertTrue(page.isProductInTable(TEST_PRODUCT));
        test.pass("Tìm thấy sản phẩm").addScreenCaptureFromPath(takeScreenshot("TC_SE_11_search_product"));
    }

    @Test
    @Order(3)
    @DisplayName("TC_SE_10: Admin sửa tên & giá sản phẩm thành công")
    void testUpdateProduct() {
        test = extent.createTest("TC_SE_10: Sửa sản phẩm");
        ProductManagePage page = loginAsAdminAndOpenProductManage();
        page.clickEditProductByName(TEST_PRODUCT);
        page.updateProduct(UPDATED_PRODUCT, "55000");

        assertTrue(page.getSuccessMessage().contains("thành công"));
        assertTrue(page.isProductInTable(UPDATED_PRODUCT));
        test.pass("Cập nhật sản phẩm thành công").addScreenCaptureFromPath(takeScreenshot("TC_SE_10_update_product"));
    }

    @Test
    @Order(4)
    @DisplayName("TC_SE_12: Admin xóa sản phẩm thành công")
    void testDeleteProduct() {
        test = extent.createTest("TC_SE_12: Xóa sản phẩm");
        ProductManagePage page = loginAsAdminAndOpenProductManage();
        page.clickEditProductByName(UPDATED_PRODUCT);
        page.deleteCurrentEditingProduct();

        assertTrue(page.getSuccessMessage().contains("Đã xóa"));
        test.pass("Xóa sản phẩm thành công").addScreenCaptureFromPath(takeScreenshot("TC_SE_12_delete_product"));
    }
}
