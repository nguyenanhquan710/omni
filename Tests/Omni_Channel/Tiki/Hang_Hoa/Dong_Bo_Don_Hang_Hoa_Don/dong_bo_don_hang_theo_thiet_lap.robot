*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../../Api/api_tiki.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           tao_don_hang_va_hoa_don_hh_thuong_kw.robot

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition

*** Test Cases ***
[Tiki] Đồng bộ đơn hàng theo option tạo hôm nay
    [Tags]    omni   order   tiki     KOL-7698    #system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo kể từ hôm nay
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Tiki] Đồng bộ đơn hàng theo option tạo sau khi thiết lập
    [Tags]    omni   order   tiki   KOL-7699    #system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo sau khi thiết lập
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}

    Đi đến trang 'đặt hàng'
    Kiểm tra đơn hàng không tồn tại                                         ${ma_dh_kv}
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Tiki] Đồng bộ đơn hàng theo option tạo hoặc cập nhật kể từ hôm nay
    [Tags]    omni   order   tiki   KOL-7700    #system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật kể từ hôm nay
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}

    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Tiki] Đồng bộ đơn hàng theo option tạo hoặc cập nhật sau khi thiết lập
    [Tags]    omni   order   tiki   KOL-7701    #system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật sau khi thiết lập
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}

    Đi đến trang 'đặt hàng'
    Kiểm tra đơn hàng không tồn tại                                         ${ma_dh_kv}
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    close all browsers