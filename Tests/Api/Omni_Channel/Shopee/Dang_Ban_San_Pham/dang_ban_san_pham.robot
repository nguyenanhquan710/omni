*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Suite Setup        Login qua API

*** Test Cases ***
Kiểm tra đăng bán sản phẩm lên sàn với hàng không có phân loại ở KV
    [Tags]     shopee   dev   system   api   order
    Kiểm tra hàng hóa KV đã được tạo