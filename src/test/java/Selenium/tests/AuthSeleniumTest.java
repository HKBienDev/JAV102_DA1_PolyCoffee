package Selenium.tests;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.Duration;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

import Selenium.pages.LoginPage;
import Selenium.pages.RegisterPage;

class AuthSeleniumTest extends BaseSeleniumTest {

    // Cập nhật đúng tài khoản ADMIN có trong DB của bạn
    private static final String ADMIN_USER = "PolyAdmin";
    private static final String ADMIN_PASS = "112009";

    @Test
    @DisplayName("TC_SE_01: Đăng ký tài khoản khách hàng mới thành công")
    void testRegisterSuccess() {
        test = extent.createTest("TC_SE_01: Đăng ký thành công");
        RegisterPage registerPage = new RegisterPage(driver);
        registerPage.open(BASE_URL);

        String unique = String.valueOf(System.currentTimeMillis()).substring(7);
        registerPage.register("Test User", "user" + unique, "09" + unique + "12",
                "user" + unique + "@test.com", "123456", "123456");

        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(ExpectedConditions.urlContains("/login?register=success"));
        assertTrue(driver.getCurrentUrl().contains("/login?register=success"));
        String shot = takeScreenshot("TC_SE_01_register_success");
        test.pass("Đăng ký thành công").addScreenCaptureFromPath(shot);
    }

    @Test
    @DisplayName("TC_SE_02: Đăng ký thất bại khi mật khẩu xác nhận không khớp")
    void testRegisterPasswordMismatch() {
        test = extent.createTest("TC_SE_02: Đăng ký sai confirmPassword");
        RegisterPage registerPage = new RegisterPage(driver);
        registerPage.open(BASE_URL);

        registerPage.register("Test User", "user_mismatch", "0912345678",
                "mismatch@test.com", "123456", "654321");

        assertEquals("Mật khẩu xác nhận không khớp!", registerPage.getClientError());
        test.pass("Hiển thị đúng lỗi client").addScreenCaptureFromPath(takeScreenshot("TC_SE_02_mismatch"));
    }

    @Test
    @DisplayName("TC_SE_04: Đăng nhập ADMIN thành công")
    void testLoginAdminSuccess() {
        test = extent.createTest("TC_SE_04: Đăng nhập ADMIN");
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, ADMIN_PASS);

        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(ExpectedConditions.urlContains("/admin/dashboard"));
        assertTrue(driver.getCurrentUrl().contains("/admin/dashboard"));
        test.pass("Chuyển hướng /admin/dashboard").addScreenCaptureFromPath(takeScreenshot("TC_SE_04_admin_login"));
    }

    @Test
    @DisplayName("TC_SE_05: Đăng nhập thất bại khi sai mật khẩu")
    void testLoginWrongPassword() {
        test = extent.createTest("TC_SE_05: Đăng nhập sai mật khẩu");
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, "wrong_pass_999");

        assertTrue(loginPage.getErrorMessage().contains("không chính xác"));
        test.pass("Hiển thị đúng lỗi sai mật khẩu").addScreenCaptureFromPath(takeScreenshot("TC_SE_05_wrong_pass"));
    }

    @Test
    @DisplayName("TC_SE_07: Đăng xuất thành công")
    void testLogoutSuccess() {
        test = extent.createTest("TC_SE_07: Đăng xuất");
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, ADMIN_PASS);

        driver.get(BASE_URL + "/logout");
        assertTrue(driver.getCurrentUrl().contains("/login?logout=success"));
        test.pass("Đăng xuất thành công").addScreenCaptureFromPath(takeScreenshot("TC_SE_07_logout"));
    }
}
