from selenium import webdriver

def create_chrome_options():
    chrome_options = webdriver.ChromeOptions()
    # chrome_options.add_argument("--headless")
    chrome_options.add_argument("start-maximized")
    # chrome_options.add_argument('window-size=1920,1080')
    chrome_options.add_argument("--disable-notifications")
    chrome_options.add_experimental_option('prefs', {'credentials_enable_service': False,
                                                     'profile': {'password_manager_enabled': False}})
    # chrome_options.add_experimental_option("profile.password_manager_enabled", False)
    chrome_options.add_experimental_option("useAutomationExtension", False)
    chrome_options.add_experimental_option("excludeSwitches", ["enable-automation"])
    return chrome_options

