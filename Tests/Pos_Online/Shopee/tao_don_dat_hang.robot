*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
#Resource           Common/Lib/common_keywords.robot
#Resource           Api/api_access.robot
#Resource           ../../../../Api/api_danhmuc_hanghoa.robot
Resource           ../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../Api/api_shopee.robot

Suite Setup        Get BearerToken as suite variable    admin
#Test Setup         Log skip test condition
*** Variables ***
${ten_sp_tren_san_c1}           SP test don POS OL chua xu ly
@{SKU_sp_tren_san_c1}           POL014sg3gj23
@{list_so_luong_sp_c1}          1
@{list_gia_san_pham}            50000
*** Test Cases ***
[Shopee] Tạo đơn hàng Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  (Chưa có tracking_no )    EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " chưa xử lý "
    [Tags]
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng       ${oder_sn}
#    close browser
    [Teardown]    Huỷ đơn hàng sàn shopee qua API    ${oder_sn}    ${SKU_sp_tren_san_c1}
testnhdb
    Huỷ đơn hàng sàn shopee qua API    KOL1644382110240    POL014sg3gj23
*** Keywords ***
Kiểm tra đơn hàng đã được đồng bộ về trong DS 'Chưa xử lý'

Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${oder_sn}     get from dictionary    ${info}     ma_dh_shopee
    set test variable    ${oder_sn}         ${oder_sn}
#    [Return]

Chờ đến khi đơn hàng thành công
    [Arguments]    ${oder_sn}
    FOR    ${i}    IN RANGE    4
        ${text}    Get thông tin đơn hàng trên kv pos          ${oder_sn}
        ${text}    convert to string    ${text}
        ${check}    run keyword and return status    should contain       ${text}    ${oder_sn}
        exit for loop if    ${check}
        run keyword if    '${i}'=='3'       FAIL     Đơn hàng không được tạo thành công
        sleep    5s
    END
    set test variable    ${text}    ${text}