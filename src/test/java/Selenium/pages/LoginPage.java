package Selenium.pages;

import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;

public class LoginPage extends BasePage {

    private final By usernameInput = By.id("username");
    private final By passwordInput = By.id("password");
    private final By submitBtn = By.id("submitBtn");
    private final By errorAlert = By.cssSelector(".alert.alert-error");
    private final By successAlert = By.cssSelector(".alert.alert-success");

    public LoginPage(WebDriver driver) {
        super(driver);
    }

    public void open(String baseUrl) {
        driver.get(baseUrl + "/login");
    }

    public void login(String username, String password) {
        type(usernameInput, username);
        type(passwordInput, password);
        click(submitBtn);
    }

    public String getErrorMessage() {
        return waitVisible(errorAlert).getText().trim();
    }

    public String getSuccessMessage() {
        return waitVisible(successAlert).getText().trim();
    }
}
