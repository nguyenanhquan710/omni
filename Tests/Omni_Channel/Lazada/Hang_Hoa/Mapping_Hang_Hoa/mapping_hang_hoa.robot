*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_danhmuc_hanghoa.robot
Resource           ../../../../../Api/api_thietlap.robot
Resource           ../../../../../Api/import.robot

Suite Setup           Get BearerToken as suite variable    admin
Test Setup            Check test run condition

*** Variables ***
#case sống chết
${ten_san_pham_tren_san_case1}              AUTO mapping hh case 1 bánh ngọt
${ma_Sku_san_pham_tren_san_case1}           automapcase11458796
${ten_san_pham_tren_KV_case1}               Auto mapping hh bánh ngọt xinh xinh đẹp
${ma_san_pham_tren_KV_case1}                automapcase11458796
#case system
${ten_sp_tren_san_2}                        Đồ chơi 2
${SKU_sp_tren_san_2}                        1162509
${ten_sp_tren_KV_2}                         AUTO lazada mapping hh case 2
${ma_sp_tren_KV_2}                          Systemlazada478d4

*** Test Cases ***
[Lazada] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    omni   mapping   KOL-1627  lazada    smoke    quick     live    dev
    Đăng nhập quản lý trên Kiotviet                           ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Lazada
    Mở menu cập nhật kết nối sàn giao dịch                              ${lazada_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_san_pham_tren_san_case1}
    Mở menu cập nhật kết nối sàn giao dịch                              ${lazada_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
#    Đi đến 'Danh mục'
#    Tìm kiếm hàng hoá trên KV                                           ${ten_san_pham_tren_KV_case1}
#    Đổi mã hàng hoá KV                                                  ${ten_san_pham_tren_KV_case1}     ${ma_Sku_san_pham_tren_san_case1}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_san_pham_tren_KV_case1}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${lazada_shop}    ${ten_san_pham_tren_san_case1}
    [Teardown]    RUN KEYWORDS    Log skip test condition
                  ...    AND    close all browsers

[Lazada] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Documentation]
    [Tags]    omni   mapping   KOL-2042   lazada    system    live   dev
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}                              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Lazada
    Mở menu cập nhật kết nối sàn giao dịch                              ${lazada_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_sp_tren_san_2}
    Tạo hàng hoá KV trên trang Danh mục qua API                         ${SKU_sp_tren_san_2}                    HH lazada này để xoá        auto_test    20000    10000    999
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_sp_tren_san_2}                    HH lazada này để xoá
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${SKU_sp_tren_san_2}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${lazada_shop}                          ${ten_sp_tren_san_2}
    [Teardown]    run keywords    Log skip test condition               AND    Xoá hàng hoá KV qua API          ${SKU_sp_tren_san_2}
    ...    AND    close all browsers

[Lazada] Mapping hàng hoá không trùng SKU tại tab liên kết kênh bán
    [Tags]    omni   mapping   KOL-2043   lazada    system    live   dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                             ${web_url}              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                               Lazada
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                 ${ten_sp_tren_san_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          ${ten_sp_tren_KV_2}
    Click liên kết kênh bán
    Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo               ${lazada_shop}
    Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo                             ${lazada_shop}
    Liên kết hàng KV lên sàn Tiki, Lazada, Shopee, Sendo                    ${ten_sp_tren_KV_2}     ${ten_sp_tren_san_2}
    Kiểm tra kết quả liên kết hàng hoá từ hh KV lên sàn                     ${ten_sp_tren_san_2}    ${SKU_sp_tren_san_2}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết         ${ten_sp_tren_san_2}    ${ten_sp_tren_KV_2}
    [Teardown]    run keywords    Xoá hàng hoá liên kết trên sàn và KV      Lazada                  ${lazada_shop}      ${ten_sp_tren_san_2}
                  ...    AND    close all browsers

[Lazada] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]    omni   mapping   KOL-2044   lazada    system    live   dev
    Login qua API
    Lấy thông tin cấu hình thiết lập                                        lazada
    Tùy chỉnh đồng bộ mapping hàng hóa                                      lazada              auto_mapping_product=${False}
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                  ${ten_sp_tren_san_2}
    Chọn danh sách hàng liên kết theo tên shop                              ${lazada_shop}
    Tìm kiếm hàng hóa trên sàn                                              ${ten_sp_tren_san_2}
    Click button thêm hàng KV tại danh sách liên kết
    Thêm hàng hoá KV mới tại danh sách liên kết                             ten_hh_KV=${ten_sp_tren_san_2}_KV
    Kiểm tra liên kết hh trên Danh sách hàng liên kết                       ${ten_sp_tren_san_2}        ${ten_sp_tren_san_2}_KV
    Đóng menu danh sách hàng liên kết
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          ${ten_sp_tren_san_2}_KV
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá           ${lazada_shop}              ${ten_sp_tren_san_2}
    [Teardown]      run keywords     Xoá hàng hoá KV qua API                ${SKU_sp_tren_san_2}    AND    close all browsers

Tạo hàng hoá trên KV chạy lần đầu trên môi trường mới
    [Tags]    omni   mapping   prepare
    [Template]    Tạo hàng hoá KV trên trang Danh mục qua API
    ${ma_san_pham_tren_KV_case1}    ${ten_san_pham_tren_KV_case1}     auto_test    20000    10000    999
    ${ma_sp_tren_KV_2}              ${ten_sp_tren_KV_2}               auto_test    20000    10000    999
*** Keywords ***
Kiểm tra liên kết hh trên Danh sách hàng liên kết
    [Arguments]     @{check_list}
    ${check}    Lấy danh sách hàng trên Sàn TMDT
    should contains      ${check}     @{check_list}

Kiểm tra kết quả liên kết hàng hoá từ hh KV lên sàn
    [Arguments]    @{check_list}
    ${ket_qua}    Lấy danh sách hh ở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo
    should contains    ${ket_qua}    @{check_list}
    Đóng popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Lazada     ${lazada_shop}    ${ten_san_pham_tren_san}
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
    Tắt tự động liên kết hàng hoá khi trùng SKU    Lazada   ${lazada_shop}
    Xoá hàng hoá liên kết trên sàn và KV    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}
    Đi đến 'Danh mục'
    wait until page finish loading
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá    ${ten_san_pham_tren_KV}
    Đổi mã hàng hoá KV    ${ten_san_pham_tren_KV}    ${ma_hang_hoa_KV}

Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá
    [Arguments]    ${ten_shop}    ${ten_san_pham_tren_san}
    ${sp_lien_ket}    thông tin liên kết kênh bán trên trang danh mục hàng hoá    Lazada
    should contains    ${sp_lien_ket}    ${ten_shop}    ${ten_san_pham_tren_san}

Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    FOR   ${i}   IN RANGE    ${retry}
        Đi đến 'Thiết lập cửa hàng'
        ${results}    Tìm kiếm hàng hoá trên sàn TMDT    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}
        ${check}   run keyword and return status    should contains    ${results}     ${ten_san_pham_KV}
        Đóng menu danh sách hàng liên kết
        exit for loop if    '${check}'=='True'
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    Hàng hoá trên sàn chưa liên kết với hàng hoá KiotViet

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}     Get lazada channel id thr API    ${lazada_shop}
    set suite variable    ${channel_id}     ${channel_id}