*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Api/Pos_Online/api_shopee.robot
Resource           ../../../Api/api_shopee.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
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
    [Tags]    POS    new    shopee     dev
    set test variable    ${sku_sp}    POL014sg3gj23
    Tạo đơn đặt hàng sàn shopee trên KV pos                 ${shopee_shop}                  ${SKU_sp_tren_san_c1}
                                                            ...    ${list_so_luong_sp_c1}   ${list_gia_san_pham}            READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                         ${web_url}                      ${account}                      ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng                                       ${oder_sn}
    Huỷ đơn hàng sàn shopee qua API                         ${order_sn}                     ${sku_sp}
    [Teardown]    close browser

[Shopee] Check chức năng sẵn sàng giao tab Đã xử lý
    [Documentation]
    [Tags]    POS    new    shopee     dev
    Tạo mã Tracking_no ngẫu nhiên
    Tạo đơn đặt hàng sàn shopee trên KV pos                 ${shopee_shop}                  ${SKU_sp_tren_san_c1}       ${list_so_luong_sp_c1}
                                                            ...     ${list_gia_san_pham}    READY_TO_SHIP               ${tracking_no}
    Đăng nhập quản lý trên Kiotviet                         ${web_url}                      ${account}                  ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    Lọc theo trạng thái giao hàng                           Chưa sẵn sàng giao
    Chọn đơn hàng đầu tiên trong DS
    Click 'Thao Tác'
    Chọn chức năng trong 'Thao tác'                         Sẵn sàng giao
    Kiểm tra đơn hàng nằm trong danh sách sẵn sàng giao     ${order_sn}
    [Teardown]    run keywords    close browser    AND    Huỷ đơn hàng sàn shopee qua API    ${order_sn}    POL014sg3gj23

[Shopee] Check chức năng In phiếu giao
    [Documentation]
    [Tags]    POS    new    shopee     dev

*** Keywords ***
Kiểm tra đơn hàng nằm trong danh sách sẵn sàng giao
    [Arguments]    ${order_sn}
    FOR    ${i}    IN RANGE    3
        ${results}    Lấy tất cả đơn hàng đã sẵn sàng giao trong DS Đã xử lý
        ${check}    run keyword and return status    list should contain value    ${results}    ${order_sn}
        exit for loop if    ${check}
        run keyword if    '${i}'=='2'     FAIL    đơn hàng '${order_sn}' không nằm trong danh sách sẵn sàng giao
        sleep    5s
    END

Chọn đơn hàng đầu tiên trong DS
    ${order_sn}    Chọn đơn hàng đầu tiên trong danh sách
    set test variable    ${order_sn}    ${order_sn}

Tạo mã Tracking_no ngẫu nhiên
    ${tracking_no}    generate random string     6     [LETTERS][NUMBERS]
    set test variable     ${tracking_no}     ${tracking_no}

Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}=${EMPTY}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    ${tracking_No}
    ${order_sn}     get from dictionary    ${info}     ma_dh_shopee
    set test variable    ${order_sn}         ${order_sn}

