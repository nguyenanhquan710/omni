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
[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]    lazada    SET_PREPARE
    Tạo hàng hoá KV trên trang Danh mục qua API     GHDCB002    auto LZD CREATE ODER Bộ mỹ phẩm 0423       auto_test    90000    70000    9999

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship
    [Tags]     	KOL-1653  lazada     smoke     dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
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
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship_pending
    [Tags]     KOL-1707    lazada    create_invoice_lazada_case2     system    dev    important
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}           pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}           ${list_don_gia_san_pham}        packed
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}           ${list_don_gia_san_pham}        ready_to_ship_pending
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship - shipped - delivered
    [Tags]     KOL-1708    lazada    quick      system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     delivered
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Vận đơn: Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Vận đơn: Trạng thái: Đang giao hàng -> Giao thành công
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped - shipped_back_success
    [Tags]     KOL-1709    lazada    quick      system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đã chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Hoàn thành     Đã chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đã chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped- failed_delivery
    [Tags]     KOL-1710  lazada    quick      system    dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}    ${list_don_gia_san_pham}     failed_delivery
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