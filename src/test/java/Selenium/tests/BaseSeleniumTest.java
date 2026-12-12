package Selenium.tests;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.openqa.selenium.OutputType;
import org.openqa.selenium.TakesScreenshot;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;

import com.aventstack.extentreports.ExtentReports;
import com.aventstack.extentreports.ExtentTest;
import com.aventstack.extentreports.reporter.ExtentSparkReporter;

import io.github.bonigarcia.wdm.WebDriverManager;

public abstract class BaseSeleniumTest {

    // Sửa lại đúng port & context path Tomcat 11 của bạn nếu khác
    protected static final String BASE_URL = System.getProperty("baseUrl", "http://localhost:8081/PolyCoffee");
    protected static ExtentReports extent;

    protected WebDriver driver;
    protected ExtentTest test;

    @BeforeAll
    static void initReport() {
        WebDriverManager.chromedriver().setup();
        ExtentSparkReporter spark = new ExtentSparkReporter("target/extent-reports/selenium-report.html");
        spark.config().setReportName("PolyCoffee Selenium E2E Report");
        extent = new ExtentReports();
        extent.attachReporter(spark);
    }

    @BeforeEach
    void startBrowser() {
        ChromeOptions options = new ChromeOptions();
        if ("true".equalsIgnoreCase(System.getProperty("headless", "false"))) {
            options.addArguments("--headless=new");
        }
        options.addArguments("--window-size=1366,768");
        driver = new ChromeDriver(options);
    }

    @AfterEach
    void closeBrowser() {
        if (driver != null) {
            driver.quit();
        }
    }

    @AfterAll
    static void flushReport() {
        if (extent != null) {
            extent.flush();
        }
    }

    protected String takeScreenshot(String name) {
        try {
            Path dir = Paths.get("target/screenshots");
            Files.createDirectories(dir);
            String ts = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss"));
            Path dest = dir.resolve(name + "_" + ts + ".png");
            File src = ((TakesScreenshot) driver).getScreenshotAs(OutputType.FILE);
            Files.copy(src.toPath(), dest);
            return dest.toAbsolutePath().toString();
        } catch (IOException e) {
            return null;
        }
    }
}
