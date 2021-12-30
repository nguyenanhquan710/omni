*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
#  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
@{ten_san_pham_tren_san_case1}                      auto LZD CREATE ODER Bộ mỹ phẩm 04
@{ma_SKU_san_pham_tren_san_case1}                   BSH
@{list_ma_hang_tren_kv}                             GHDCB002
@{list_ten_san_pham_tren_kv}                        auto LZD CREATE ODER Bộ mỹ phẩm 0423
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            90000

*** Test Cases ***
[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]    lazada    SET_PREPARE
    Tạo hàng hoá KV trên trang Danh mục qua API     GHDCB002    auto LZD CREATE ODER Bộ mỹ phẩm 0423       auto_test    90000    70000    9999

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship
    [Tags]     	KOL-1653  lazada     smoke     dev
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
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}    ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship_pending
    [Tags]     KOL-1707    lazada    create_invoice_lazada_case2     system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                              ${web_url}    ${account}    ${password}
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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn trên KV với sản phẩm thường trạng thái ready_to_ship - shipped - delivered
    [Tags]     KOL-1708    lazada    create_invoice_lazada_case3     system    dev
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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped - shipped_back_success
    [Tags]     KOL-1709    lazada    create_invoice_lazada_case4     system    dev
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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped- failed_delivery
    [Tags]     KOL-1710  lazada    create_invoice_lazada_case5     system    dev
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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

[Lazada] Tạo hoá đơn ready_to_ship - shipped- shipped_back
    [Tags]     KOL-1711  lazada    create_invoice_lazada_case9     system    dev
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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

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
    [Teardown]    Teardown cho tạo hoá đơn     ${ma_hd_kv}    ${ma_dh_kv}

*** Keywords ***
Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    6
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        run keyword if    ${i}==5   fail    ${result}
        sleep   10s
    END

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}

Tìm hoá đơn trên trang Hoá đơn
    [Arguments]    ${ma_hd_kv}
    FOR     ${i}    IN RANGE    6
        ${check}    run keyword and return status    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        exit for loop if    '${check}'=='True'
        run keyword if   '${i}'=='5'   Fail    Không tìm thấy mã hoá đơn
        sleep   10s
    END

Kiểm tra trạng thái đơn hàng và trạng thái vận đơn
    [Arguments]    ${trang_thai_don_hang}    ${trang_thai_van_don}
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    6x    30s    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail    Không tạo đơn hàng thành công

Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}    ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}     ${list_thanh_tien}
    ${giam_gia}    evaluate    0
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    ${ma_kh}   Get customer code by ma dh frm API                ${ma_dh_kv}
    Kiểm tra giá trị mã đặt hàng trên hóa đơn                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng trên hóa đơn                 ${ma_kh} - ${ten_kh}
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}${SPACE}
#    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        Việt Nam
    Kiểm tra giá trị phường xã trên hóa đơn                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng trên hóa đơn
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_kv}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng trên hóa đơn             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng trên hóa đơn            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng trên hóa đơn                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng trên hóa đơn                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng trên hóa đơn      0

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Lazada     ${lazada_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

Tạo đơn đặt hàng trên sàn Lazada
    [Arguments]    ${list_sku_san_pham}    ${oder_status}
    ${info}     Tạo đơn đặt hàng Lazada qua API     ${list_sku_san_pham}    ${oder_status}
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hoa_don_kv}   Set Variable    HDLZD_${get_oder_id}.1
    set test variable    ${ma_dh_kv}     ${ma_dh_kv}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${ma_hd_kv}     ${ma_hoa_don_kv}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${order_number}    ${order_number}
    set test variable    ${ma_dh}         ${get_oder_id}
    log to console       check mã đơn hàng ${ma_dh_kv}

Xoá khách hàng
    [Arguments]    ${dien_thoai}
    Delete customer by phone number thr API      ${dien_thoai}

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_hd_kv}    ${ma_dh_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    ${get_id_kh}   ${get_ma_kh}    Get customer id and code by number phone thr API   ${dien_thoai}
    Delete customer   ${get_id_kh}
    close browser

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}