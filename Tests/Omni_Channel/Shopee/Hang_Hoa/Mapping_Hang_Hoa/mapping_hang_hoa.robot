*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_danhmuc_hanghoa.robot

Suite Setup        Get BearerToken as suite variable    admin
Test Setup         Check test run condition

*** Variables ***
${ten_san_pham_tren_san_case1}     auto mapping hang hoa case 1 Sữa 887670
${ma_Sku_san_pham_tren_san_case1}    SP00909887670
${ten_san_pham_tren_KV_case1}    Auto mapping hh case cho shopee
${ma_san_pham_tren_KV_case1}    automaphhcase1_shopee

*** Test Cases ***
[Shopee] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1622   shopee    smoke    live   dev    quick    important
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_san_pham_tren_san_case1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên KV                                           ${ten_san_pham_tren_KV_case1}
    #đổi mã hàng trùng với SKU
    Đổi mã hàng hoá KV                                                  ${ten_san_pham_tren_KV_case1}     ${ma_Sku_san_pham_tren_san_case1}
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}
    [Teardown]    RUN KEYWORDS    Log skip test condition
    ...    AND    Xoá liên kết hàng hoá và tắt tự động mapping hàng hoá      ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}      ${ma_san_pham_tren_KV_case1}
    ...    AND    Close browser

*** Keywords ***
Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${ten_san_pham_tren_san_case1}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Tìm kiếm hàng hoá trên KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check}   run keyword and return status    Tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_tren_san}
    run keyword if    '${check}'=='False'    Tạo hàng hoá KV trên trang Danh mục qua API     ${ma_san_pham_tren_KV_case1}    ${ten_san_pham_tren_KV_case1}     auto_test    20000    10000    999
    run keyword if    '${check}'=='False'    run keywords     reload page     AND    Tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_tren_san}

xoá liên kết hàng hoá và tắt tự động mapping hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}     ${ten_san_pham_tren_KV}    ${ma_hang_hoa_KV}
    Đi đến 'Thiết lập cửa hàng'
    Tắt tự động liên kết hàng hoá khi trùng SKU    Shopee   ${shopee_shop}
    Xoá hàng hoá liên kết trên sàn và KV    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}
    Đi đến 'Danh mục'
    wait until page finish loading
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá    ${ten_san_pham_tren_KV}
    Đổi mã hàng hoá KV    ${ten_san_pham_tren_KV}    ${ma_hang_hoa_KV}

Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá
    [Arguments]    ${ten_shop}    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    Đi đến 'Danh mục'
    wait until page finish loading
    tìm kiếm hàng hoá trên trang danh mục hàng hoá     ${ten_san_pham_KV}
    ${sp_lien_ket}    thông tin liên kết kênh bán trên trang danh mục hàng hoá    Shopee
    should contains    ${sp_lien_ket}    ${ten_shop}    ${ten_san_pham_tren_san}

Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    FOR   ${i}   IN RANGE    ${retry}
        Đi đến 'Thiết lập cửa hàng'
        ${results}    Tìm kiếm hàng hoá trên sàn TMDT    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}
        ${check}   run keyword and return status    should contains    ${results}     ${ten_san_pham_KV}
        Đóng menu danh sách hàng liên kết
        exit for loop if    '${check}'=='True'
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    Hàng hoá trên sàn chưa liên kết với hàng hoá KiotViet

