package Selenium.pages;

import org.openqa.selenium.Alert;
import org.openqa.selenium.By;
import org.openqa.selenium.WebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;

public class ProductManagePage extends BasePage {

    private final By categorySelect = By.id("categoryId");
    private final By nameInput = By.id("name");
    private final By priceInput = By.id("price");
    private final By descInput = By.id("description");
    private final By addBtn = By.cssSelector("button[name='action'][value='create']");
    private final By updateBtn = By.cssSelector("button[name='action'][value='update']");
    private final By deleteBtn = By.cssSelector("button[name='action'][value='delete']");
    private final By searchInput = By.cssSelector("form.search-form input[name='keyword']");
    private final By searchBtn = By.cssSelector("form.search-form button[type='submit']");
    private final By successAlert = By.cssSelector(".alert.alert-success");
    private final By errorAlert = By.cssSelector(".alert.alert-error");
    private final By tableBody = By.cssSelector("table tbody");

    public ProductManagePage(WebDriver driver) {
        super(driver);
    }

    public void open(String baseUrl) {
        driver.get(baseUrl + "/admin/product-manage");
    }

    public void createProduct(int categoryIndex, String name, String price, String desc) {
        Select select = new Select(waitVisible(categorySelect));
        select.selectByIndex(categoryIndex);
        type(nameInput, name);
        type(priceInput, price);
        type(descInput, desc);
        click(addBtn);
    }

    public void searchProduct(String keyword) {
        type(searchInput, keyword);
        click(searchBtn);
    }

    public void clickEditProductByName(String productName) {
        By editLink = By.xpath("//table//tbody//tr[td//strong[contains(text(),'" + productName
                + "')]]//a[contains(@href,'action=edit')]");
        click(editLink);
    }

    public void updateProduct(String newName, String newPrice) {
        type(nameInput, newName);
        type(priceInput, newPrice);
        click(updateBtn);
    }

    public void deleteCurrentEditingProduct() {
        click(deleteBtn);
        Alert alert = wait.until(ExpectedConditions.alertIsPresent());
        alert.accept();
    }

    public boolean isProductInTable(String productName) {
        return waitVisible(tableBody).getText().contains(productName);
    }

    public String getSuccessMessage() {
        return waitVisible(successAlert).getText().trim();
    }

    public String getErrorMessage() {
        return waitVisible(errorAlert).getText().trim();
    }
}
