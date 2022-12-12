*** Settings ***
Library       String
Library       DateTime
Resource      ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource      ../../../Api/Mobile/api_hang_hoa.robot
Resource      ../../../Common/Lib/common_keywords.robot
Resource      ../../../Api/Mobile/api_dang_nhap.robot
Resource      ../../../Api/Mobile/api_tiktok.robot
Resource      ../../../Api/Mobile/api_don_hang.robot

*** Variables ***
*** Keywords ***
Set bearer token cho testcase mobile
    ${bearer}    get bearer token from app     ${retailer}     ${user_name}     ${password}
    set test variable        ${bearer}     ${bearer}

Tạo đơn đặt hàng Tiktok
    [Arguments]    ${list_sku_san_pham}
    ${order_id}    Tạo đơn đặt hàng tiktok qua API     ${list_sku_san_pham}      ${tiktok_shop}
    Tạo order settlements cho đơn tiktok            ${order_id}       ${tiktok_shop}
    Call webhook tiktok         ${order_id}         ${tiktok_shop}
    set test variable           ${order_id}         ${order_id}