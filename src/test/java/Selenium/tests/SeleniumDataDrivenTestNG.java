package Selenium.tests;

import static org.testng.Assert.*;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;
import org.testng.ITestResult;
import org.testng.annotations.AfterClass;
import org.testng.annotations.AfterMethod;
import org.testng.annotations.BeforeClass;
import org.testng.annotations.BeforeMethod;
import org.testng.annotations.DataProvider;
import org.testng.annotations.Test;

import com.aventstack.extentreports.ExtentReports;
import com.aventstack.extentreports.ExtentTest;
import com.aventstack.extentreports.reporter.ExtentSparkReporter;

import Selenium.pages.LoginPage;
import Selenium.pages.ProductManagePage;
import io.github.bonigarcia.wdm.WebDriverManager;

/**
 * Y4 — Selenium POM kết hợp TestNG:
 * - Phân nhóm Test Groups (smoke / regression) & ràng buộc phụ thuộc
 * (dependsOnMethods)
 * - Data-Driven Testing với @DataProvider
 * - Tự động chụp ảnh màn hình khi Test thất bại -> docs/test/fail/selenium/
 * và khi thành công -> docs/test/success/selenium/
 */
public class SeleniumDataDrivenTestNG {

    private static final String BASE_URL = System.getProperty("baseUrl", "http://localhost:8080/PolyCoffee");
    private static final String ADMIN_USER = "PolyAdmin";
    private static final String ADMIN_PASS = "112009";

    private ExtentReports extent;
    private ExtentTest extentTest;
    private WebDriver driver;

    @BeforeClass(alwaysRun = true)
    public void initSuite() {
        WebDriverManager.chromedriver().setup();
        ExtentSparkReporter spark = new ExtentSparkReporter("docs/test/selenium-datadriven-report.html");
        spark.config().setReportName("PolyCoffee Y4 — Selenium Data-Driven & Groups Report");
        extent = new ExtentReports();
        extent.attachReporter(spark);
    }

    @BeforeMethod(alwaysRun = true)
    public void setUp() {
        ChromeOptions options = new ChromeOptions();
        if ("true".equalsIgnoreCase(System.getProperty("headless", "false"))) {
            options.addArguments("--headless=new");
        }
        options.addArguments("--window-size=1366,768");
        driver = new ChromeDriver(options);
    }

    /**
     * Tự động chụp ảnh màn hình khi test PASS hoặc FAIL và lưu đúng thư mục:
     * - FAIL -> docs/test/fail/selenium/
     * - PASS -> docs/test/success/selenium/
     */
    @AfterMethod(alwaysRun = true)
    public void tearDown(ITestResult result) {
        if (driver != null) {
            boolean failed = result.getStatus() == ITestResult.FAILURE;
            String folder = failed ? "docs/test/fail/selenium" : "docs/test/success/selenium";
            String screenshotPath = captureScreenshot(folder, result.getName());

            if (extentTest != null) {
                if (failed) {
                    extentTest.fail(result.getThrowable());
                    if (screenshotPath != null) {
                        extentTest.addScreenCaptureFromPath(screenshotPath);
                    }
                } else if (result.getStatus() == ITestResult.SUCCESS) {
                    extentTest.pass("PASSED");
                    if (screenshotPath != null) {
                        extentTest.addScreenCaptureFromPath(screenshotPath);
                    }
                }
            }
            driver.quit();
        }
    }

    @AfterClass(alwaysRun = true)
    public void flushReport() {
        if (extent != null) {
            extent.flush();
        }
    }

    @DataProvider(name = "invalidLoginData")
    public Object[][] invalidLoginData() {
        return new Object[][] {
                { "admin", "sai_mat_khau_1", "không chính xác" },
                { "khong_ton_tai_999", "123456", "không chính xác" },
                { "admin", "000000", "không chính xác" }
        };
    }

    @Test(groups = {
            "regression" }, dataProvider = "invalidLoginData", description = "Y4 Data-Driven: Đăng nhập thất bại với nhiều bộ dữ liệu sai")
    public void testInvalidLoginDataDriven(String username, String password, String expectedKeyword) {
        extentTest = extent.createTest("Data-Driven Login Fail: " + username + " / " + password);
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(username, password);

        assertTrue(loginPage.getErrorMessage().contains(expectedKeyword),
                "Không thấy thông báo lỗi chứa: " + expectedKeyword);
    }

    @Test(groups = { "smoke", "regression" }, description = "Y4 Smoke: Đăng nhập ADMIN thành công")
    public void testAdminLoginSmoke() {
        extentTest = extent.createTest("Smoke: Admin Login");
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, ADMIN_PASS);

        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(ExpectedConditions.urlContains("/admin/dashboard"));
        assertTrue(driver.getCurrentUrl().contains("/admin/dashboard"));
    }

    @Test(groups = { "smoke", "regression" }, dependsOnMethods = {
            "testAdminLoginSmoke" }, description = "Y4 Dependency: Truy cập quản lý sản phẩm sau khi Admin login")
    public void testOpenProductManageAfterLogin() {
        extentTest = extent.createTest("Dependency: Open Product Manage");
        LoginPage loginPage = new LoginPage(driver);
        loginPage.open(BASE_URL);
        loginPage.login(ADMIN_USER, ADMIN_PASS);
        new WebDriverWait(driver, Duration.ofSeconds(10))
                .until(ExpectedConditions.urlContains("/admin/dashboard"));

        ProductManagePage productPage = new ProductManagePage(driver);
        productPage.open(BASE_URL);
        assertTrue(driver.getCurrentUrl().contains("/admin/product-manage"));
    }

    private String captureScreenshot(String folder, String testName) {
        try {
            Path dir = Paths.get(folder);
            Files.createDirectories(dir);
            String ts = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss"));
            Path dest = dir.resolve(testName + "_" + ts + ".png");
            File src = ((TakesScreenshot) driver).getScreenshotAs(OutputType.FILE);
            Files.copy(src.toPath(), dest);
            return dest.toAbsolutePath().toString();
        } catch (IOException e) {
            return null;
        }
    }
}
