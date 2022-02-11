*** Settings ***
Resource           ../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/ban_hang_online.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/chua_xu_ly.robot
Resource           ../../../Web/Pos_Online/Ban_hang_online/da_xu_ly.robot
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
@{list_ten_sp_tren_san}         Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{list_SKU_sp_tren_san}         BALO            MSNY1                       SP003035
@{list_so_luong_sp_tren_san}    2               3                           4
@{list_gia_sp_tren_san}         10000           100000                      150000

*** Test Cases ***
[Shopee] Tạo đơn hàng Chưa xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  (Chưa có tracking_no )    EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " chưa xử lý "
    [Tags]      POS-01
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng       ${order_sn}
    [Teardown]    close all browsers

[Shopee] Đơn hàng có trạng thái UNPAID trên sàn không đồng bộ về DS "chưa xử lý"
    [Documentation]    Tạo đơn hàng trên sàn có trạng thái UNPAID (chưa cập nhật trạng thái)        EXPECT: Đơn hàng không đồng bộ về DS "chưa xử lý"
    [Tags]    POS-02
    Tạo đơn hàng có trạng thái UNPAID trên sàn Shopee Pos Online    ${shopee_shop}    ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet                 ${web_url}      ${account}      ${password}
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Thay đổi trạng thái đơn hàng bằng cách hủy đơn hàng trên sàn shopee
    [Documentation]    Đơn hàng trong DS 'Chưa xử lý' -> Hủy đơn hàng trên sàn -> Đơn hàng ra khỏi DS 'Chưa xử lý'
    [Tags]    POS-03
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
#    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
#    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Huỷ đơn hàng sàn shopee qua API     ${order_sn}     POL014sg3gj23
#    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Kiểm tra bộ lọc gian hàng và ngày đặt hàng

[Shopee] Kiểm tra nút 'Chuẩn bị hàng'
    [Documentation]    Chuẩn bị hàng -> đơn hàng chuyển từ tab 'chưa xử lý' sang tab 'đã xử lý'
    [Tags]    POS-06
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Chuẩn bị hàng
    Kiểm tra đơn hàng ở trong DS 'Đã xử lý'
    [Teardown]    close all browsers

[Shopee] Kiểm tra nút 'Hủy đơn hàng'
    [Documentation]    Hủy đơn hàng -> đơn hàng ra khỏi DS 'chưa xử lý'-> hiển thị trong tab 'đã hủy' trên sàn shopee
    [Tags]    POS-07
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'     ${order_sn}
    Hủy đơn hàng
    Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'    ${order_sn}
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng Đã xử lý
    [Documentation]    Tạo Đơn hàng trên sàn có trạng thái " READ_TO_SHIP "  + có tracking_no     EXPECT: Đơn hàng  0001MH  đồmh bộ về trong DS " đã xử lý "
    [Tags]      POS-08
    Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos     ${shopee_shop}      ${SKU_sp_tren_san_c1}     ${list_so_luong_sp_c1}   ${list_gia_san_pham}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Đã xử lý' Pos Online
    page should contain element    //span[contains(text(),'${order_sn}')]
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng có 3 hàng hóa trên sàn
    [Documentation]    Tạo Đơn hàng có 3 hàng hóa trên sàn có trạng thái " READ_TO_SHIP "  + ko có tracking_no     EXPECT: Hiển thị ra danh sách 2 hàng và 'xem thêm' trong DS " chưa xử lý "
          ...          EXPECT: Hiển thị ra danh sách 2 hàng và 'xem thêm' trong DS " chưa xử lý "
          ...          Click vào xem thêm sẽ show ra hàng hóa còn lại
    [Tags]      POS-09
    Tạo đơn đặt hàng sàn shopee trên KV pos     ${shopee_shop}      ${list_SKU_sp_tren_san}     ${list_so_luong_sp_tren_san}   ${list_gia_sp_tren_san}    READY_TO_SHIP
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng    ${order_sn}
    Kiểm tra giao diện hiển thị ra danh sách 2 hàng và button xem thêm
    [Teardown]    close all browsers



*** Keywords ***
Kiểm tra đơn hàng đã ở trong DS 'Chưa xử lý'
    [Arguments]    ${order_sn}
    Đi đến trang 'Chưa xử lý' Pos Online
    Tìm kiếm đơn hàng       ${order_sn}
    page should contain element        //span[contains(text(),'${order_sn}')]

Kiểm tra đơn hàng không ở trong DS 'Chưa xử lý'
    [Arguments]    ${order_sn}
    Đi đến trang 'Chưa xử lý' Pos Online
    Wait Element And Input Text    ${textbox_tim_kiem_dh}       ${order_sn}
    wait until page finish loading
    page should contain    Không tìm thấy đơn hàng nào phù hợp

Kiểm tra đơn hàng ở trong DS 'Đã xử lý'
    [Arguments]    ${order_sn}
    Đi đến trang 'Đã xử lý' Pos Online
    page should contain element    //span[contains(text(),'${order_sn}')]

Tạo đơn đặt hàng sàn shopee trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    tracking_No=${EMPTY}
    ${order_sn}     get from dictionary    ${info}     ma_dh_shopee
    set test variable    ${order_sn}         ${order_sn}

Tạo đơn đặt hàng sàn shopee có trackingNo trên KV pos
    [Arguments]    ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}
    ${info}     Tạo đơn hàng sàn Shopee Pos Online      ${input_shopee}    ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${order_Status}    123456
    ${order_sn}     get from dictionary    ${info}     ma_dh_shopee
    set test variable    ${order_sn}         ${order_sn}

Kiểm tra giao diện hiển thị ra danh sách 2 hàng và button xem thêm
#    ${lenght}   get length    @{list_ten_sp_tren_san}
#    FOR     ${i}    IN    @{list_ten_sp_tren_san}
#        run keyword if    '${i}'<'2'   page should contain element    //div[text()=' ${i} ']
#    END
    page should contain element    //div[text()=' Balo cho bé ']
    page should contain element    //div[text()=' Muối sấy Ngọc Yến ']
    page should contain element    ${button_xem_them}
    wait element and click         ${button_xem_them}
    element should be visible      ${button_thu_gon}
    page should contain element    //div[text()=' Nắp cốc silicon ']
#Chờ đến khi đơn hàng thành công
#    [Arguments]    ${oder_sn}
#    FOR    ${i}    IN RANGE    4
#        ${text}    Get thông tin đơn hàng trên kv pos          ${oder_sn}
#        ${text}    convert to string    ${text}
#        ${check}    run keyword and return status    should contain       ${text}    ${oder_sn}
#        exit for loop if    ${check}
#        run keyword if    '${i}'=='3'       FAIL     Đơn hàng không được tạo thành công
#        sleep    5s
#    END
#    set test variable    ${text}    ${text}

#Chờ đến khi đơn hàng thành công
#    [Arguments]    ${order_sn}
#    ${check}    run keyword and return status    wait until keyword succeeds    10x     15s     Assert order exist succeed      ${order_sn}
#    run keyword if    '${check}'=='False'       fail    Tạo đơn hàng không thành công

