*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${sku_sp_shopee_1}              shopee10002021z
*** Test Cases ***
[Shopee] Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]
    Hủy kết nối giữa hh sàn và Kv nếu có                    ${sku_sp_shopee_1}
    Kiểm tra hàng hóa KV đã được tạo                        shopee10002021zKVgsh        hàng test pos shopee liên kết 1 - 1
    Liên kết hàng hóa sàn và Kv pos 1 -1                    ${shopee_shop}              shopee10002021z     shopee10002021zKVgsh
    [Teardown]     Hủy kết nối giữa hh sàn và Kv nếu có     ${sku_sp_shopee_1}

Kiểm tra liên kết hàng hóa tại từng kết nối 1-n
    [Documentation]    liên kết hàng hóa không trùng sku - liên kết = tay
    [Tags]

hdjdksk
    Liên kết hàng hóa sàn và Kv pos 1 -1        ${shopee_shop}     shopee10002021z    shopee10002021zKVgsh
    Xóa liên kết hàng hóa pos    ${shopee_shop}     shopee10002021z