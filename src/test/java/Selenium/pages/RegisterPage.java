package Selenium.pages;

import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;

public class RegisterPage extends BasePage {

    private final By fullNameInput = By.id("fullName");
    private final By usernameInput = By.id("username");
    private final By phoneInput = By.id("phone");
    private final By emailInput = By.id("email");
    private final By passwordInput = By.id("password");
    private final By confirmPasswordInput = By.id("confirmPassword");
    private final By submitBtn = By.id("submitBtn");
    private final By serverErrorAlert = By.cssSelector(".alert.alert-error:not(#clientError)");
    private final By clientErrorAlert = By.id("clientError");

    public RegisterPage(WebDriver driver) {
        super(driver);
    }

    public void open(String baseUrl) {
        driver.get(baseUrl + "/register");
    }

    public void register(String fullName, String username, String phone, String email,
            String password, String confirmPassword) {
        type(fullNameInput, fullName);
        type(usernameInput, username);
        type(phoneInput, phone);
        if (email != null && !email.isEmpty()) {
            type(emailInput, email);
        }
        type(passwordInput, password);
        type(confirmPasswordInput, confirmPassword);
        click(submitBtn);
    }

    public String getClientError() {
        return waitVisible(clientErrorAlert).getText().trim();
    }

    public String getServerError() {
        return waitVisible(serverErrorAlert).getText().trim();
    }
}
