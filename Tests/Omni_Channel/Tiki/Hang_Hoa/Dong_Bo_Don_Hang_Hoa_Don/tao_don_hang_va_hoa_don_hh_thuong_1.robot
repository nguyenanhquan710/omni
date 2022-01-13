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

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Test Cases ***
[Tiki] Tạo sản phẩm Kv khi lần đầu chạy TC trên shop mới
    [Tags]   tiki    Prepare
    [Template]    Tạo hàng hoá KV trên trang Danh mục qua API
    ATtikicreateODERcase1               Auto create oder Tiki Bút bi                auto_test    6000          1000           9999
    ATtikicreateODERError123            Auto tạo đơn đặt hàng lỗi Tiki son môi      auto_test    14000         10000           55465

[Tiki] Tạo đơn đặt hàng trên KV trạng thái processing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]      tiki    create_oder_TIKI_case2   system   smoke   dev   important
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${get_ma_dh_tiki} trên Tiki
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Tạo đơn đặt hàng trên KV trạng thái queueing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]      tiki    create_oder_TIKI_case3     system      dev
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       queueing
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${get_ma_dh_tiki} trên Tiki
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Huỷ đơn đặt hàng trên KV
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]      tiki    create_oder_TIKI_case4     system      dev
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       queueing
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       canceled
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Chờ đến khi đơn hàng thay đổi trạng thái                                ${ma_dh_kv}                             Đã hủy
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
                                                                            ...    trang_thai=Đã hủy
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn KHÔNG thành công: ${ma_hd_kv} (cho đơn đặt hàng: ${ma_dh_kv})
                                                                            ...    lý do: đơn đặt hàng đã hủy trên Tiki
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready_to_ship - shipping
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]      tiki    quick          smoke      dev
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       picking
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang lấy hàng
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        packaging
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        finished_packing
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        ready_to_ship
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đã lấy hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đã lấy hàng
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        shipping
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang giao hàng
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}