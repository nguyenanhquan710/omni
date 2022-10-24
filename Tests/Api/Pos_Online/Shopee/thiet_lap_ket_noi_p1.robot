*** Settings ***
Resource           ../../../../Tests/Api/Pos_Online/Shopee/Keyword/thiet_lap_ket_noi_kw.robot

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
${sku_sp_shopee_1}              shopee10002021z
*** Test Cases ***
[Shopee] Kiểm tra liên kết hàng hóa tại từng kết nối 1-1
    [Tags]
    Kiểm tra hàng hóa KV đã được tạo                     shopee10002021zKVgsh     hàng test pos shopee liên kết 1 - 1
    Liên kết hàng hóa sàn và Kv pos 1 -1        ${shopee_shop}     shopee10002021z    shopee10002021zKVgsh

hdjdksk
     get product kv info thr api    shopee10002021zKVgsh