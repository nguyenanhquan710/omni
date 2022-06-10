*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           tao_hoa_don_hh_thuong_kw.robot

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Test Cases ***
[Lazada] Đồng bộ đơn hàng theo option tạo hôm nay
    [Tags]    omni   order    KOL-7679    lazada   #system   dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo kể từ hôm nay
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Lazada] Đồng bộ đơn hàng theo option tạo sau khi thiết lập
    [Tags]    omni   order    lazada    KOL-7680    #system   dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo sau khi thiết lập
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Đi đến trang 'đặt hàng'
    Kiểm tra đơn hàng không tồn tại                                         ${ma_dh_kv}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Lazada] Đồng bộ đơn hàng theo option tạo hoặc cập nhật từ hôm nay
    [Tags]    omni   order    lazada     KOL-7681    #system   dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật kể từ hôm nay
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    close all browsers

[Lazada] Đồng bộ đơn hàng theo option tạo hoặc cập nhật sau khi thiết lập
    [Tags]    omni   order    lazada     KOL-7682    #system   dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Tắt tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình đồng bộ đơn hàng tạo hoặc cập nhật sau khi thiết lập
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Đi đến trang 'đặt hàng'
    Kiểm tra đơn hàng không tồn tại                                         ${ma_dh_kv}
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    close all browsers