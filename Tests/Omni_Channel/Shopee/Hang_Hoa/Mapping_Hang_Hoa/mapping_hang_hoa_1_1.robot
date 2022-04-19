*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_danhmuc_hanghoa.robot
Resource           ../../../../../Api/api_shopee.robot

Suite Setup        Get BearerToken as suite variable    admin
Test Setup         Check test run condition

*** Variables ***
#case sống chết
${ten_san_pham_tren_san_case1}              auto mapping hang hoa case 1 Sữa 887670
${ma_Sku_san_pham_tren_san_case1}           SP00909887670
${ten_san_pham_tren_KV_case1}               Auto mapping hh case cho shopee
${ma_san_pham_tren_KV_case1}                automaphhcase1_shopee
#case system
${ten_sp_tren_san_2}                        SP Test 1 vs n Khăn ướt bb
${SKU_sp_tren_san_2}                        shopee1vsn157
${ten_sp_tren_KV_2}                         AUTO Systemshopee mapping hh case 2
${ma_sp_tren_KV_2}                          Systemshopee478s4
*** Test Cases ***
[Shopee] Tự động mapping hàng hoá nếu trùng SKU
    [Documentation]  -1 shop trên sàn có 1 Sp A trên sàn có SKU và 123 -SP B trên kv có mã hàng là 123  => TỰ ĐỘNG LIÊN KẾT SP A TRÊN SÀN A - B TRÊN KV
    [Tags]    KOL-1622   shopee    smoke    live   dev   quick    #important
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
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_san_pham_tren_KV_case1}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    ${ten_san_pham_tren_san_case1}
    [Teardown]    run keywords    Log skip test condition
    ...    AND    Xoá liên kết hàng hoá và tắt tự động mapping hàng hoá      ${ten_san_pham_tren_san_case1}    ${ten_san_pham_tren_KV_case1}      ${ma_san_pham_tren_KV_case1}
    ...    AND    close all browsers

[Shopee] Xoá hàng hoá KV có liên kết với sàn TMĐT
    [Documentation]
    [Tags]    KOL-2048   shopee    system    live   dev
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}                              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_sp_tren_san_2}
    Tạo hàng hoá KV trên trang Danh mục qua API                         ${SKU_sp_tren_san_2}                    HH shopee này để xoá        auto_test    20000    10000    999
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     ${ten_sp_tren_san_2}                    HH shopee này để xoá
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${SKU_sp_tren_san_2}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}                          ${ten_sp_tren_san_2}
    [Teardown]    run keywords    Log skip test condition               AND    Xoá hàng hoá KV qua API          ${SKU_sp_tren_san_2}
    ...    AND    close all browsers

[Shopee] Mapping hàng hoá không trùng SKU tại tab liên kết kênh bán
    [Tags]    KOL-2049   shopee    system    live   dev    #important
    [Setup]    Đăng nhập quản lý trên Kiotviet                               ${web_url}              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                  ${ten_sp_tren_san_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                          ${ten_sp_tren_KV_2}
    Click liên kết kênh bán
    Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo               ${shopee_shop}
    Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo                             ${shopee_shop}
    Liên kết hàng KV lên sàn Tiki, Lazada, Shopee, Sendo                    ${ten_sp_tren_KV_2}     ${ten_sp_tren_san_2}
    Kiểm tra kết quả liên kết hàng hoá từ hh KV lên sàn                     ${ten_sp_tren_san_2}    ${SKU_sp_tren_san_2}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Shopee
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết         ${ten_sp_tren_san_2}    ${ten_sp_tren_KV_2}
    [Teardown]    run keywords    Xoá hàng hoá liên kết trên sàn và KV      Shopee                  ${shopee_shop}      ${ten_sp_tren_san_2}
    ...    AND    close all browsers

[Shopee] Thêm hàng hoá trên popup Danh sách hàng liên kết
    [Tags]    KOL-2050   shopee    system    live   dev    #important
    Đăng nhập quản lý trên Kiotviet                                     ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV              ${ten_sp_tren_san_2}
    Chọn danh sách hàng liên kết theo tên shop                          ${shopee_shop}
    Tìm kiếm hàng hóa trên sàn                                          ${ten_sp_tren_san_2}
    Click button thêm hàng KV tại danh sách liên kết
    Thêm hàng hoá KV mới tại danh sách liên kết                         ten_hh_KV=${ten_sp_tren_san_2}_KV
    Kiểm tra liên kết hh trên Danh sách hàng liên kết                   ${ten_sp_tren_san_2}     ${ten_sp_tren_san_2}_KV
    Đóng menu danh sách hàng liên kết
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_sp_tren_san_2}_KV
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    ${ten_sp_tren_san_2}
    [Teardown]      run keywords     Xoá hàng hoá KV qua API            ${SKU_sp_tren_san_2}    AND    close all browsers

[Shopee] Tạo sản phẩm trên sàn có SKU trùng với mã hàng KV
    [Tags]    KOL-xsa   shopee    system    dev    #important
    [Setup]    Đăng nhập quản lý trên Kiotviet                          ${web_url}              ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                              ${shopee_shop}
    Bật tính năng tự động liên kết hàng hoá khi trùng SKU
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo sản phẩm trên sàn shopee Platform SANDBOX                       case 4 test trung sku shopee KV    ${ma_sp_tren_KV_2}     100000    5
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết     case 4 test trung sku shopee KV    ${ten_sp_tren_KV_2}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                      ${ten_sp_tren_KV_2}
    Kiểm tra kết quả liên kết trên Liên kết kênh bán tab hàng hoá       ${shopee_shop}    case 4 test trung sku shopee KV
    [Teardown]    run keywords    Xoá sản phẩm trên sàn shopee Platform SANDBOX         ${shopee_shop}    ${ma_sp_tren_KV_2}
                    ...    AND    close all browsers

Tạo hàng hoá chạy lần đầu trên môi trường mới
    [Tags]    prepare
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
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${ten_san_pham_tren_san}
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
    [Arguments]    ${ten_shop}    ${ten_san_pham_tren_san}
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

