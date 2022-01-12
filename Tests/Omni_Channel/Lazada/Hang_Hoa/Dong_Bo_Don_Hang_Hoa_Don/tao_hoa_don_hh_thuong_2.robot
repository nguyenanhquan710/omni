*** Settings ***
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../../Api/api_lazada.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           tao_hoa_don_hh_thuong_kw.robot

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Test Cases ***
[Lazada] Tạo hoá đơn ready_to_ship - shipped- shipped_back
    [Tags]     KOL-1711  lazada    create_invoice_lazada_case9     system    dev    important
    [Setup]    Đăng nhập quản lý trên Kiotviet                              ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped_back
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                               ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Vận đơn: Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Vận đơn: Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped- package_scrapped
    [Tags]     KOL-1712    lazada    create_invoice_lazada_case6     system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                              ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     package_scrapped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                               ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Vận đơn: Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Vận đơn: Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped- lost_by_3pl
    [Tags]     KOL-1713    lazada    create_invoice_lazada_case7     system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                              ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     lost_by_3pl
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                               ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Vận đơn: Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Vận đơn: Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped - damaged_by_3pl
    [Tags]     KOL-1714    lazada    create_invoice_lazada_case8     system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                              ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}    pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     damaged_by_3pl
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                               ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Vận đơn: Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Vận đơn: Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}
