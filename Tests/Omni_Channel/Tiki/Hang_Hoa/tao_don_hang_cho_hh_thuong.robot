*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_tiki.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
*** Variables ***
#case 1 tạo đơn đặt hàng
@{list_SKU_sp_tren_san_1}                   12111841
@{list_ten_sp_tren_san_1}                   Gấu Bông Gối Ôm Hình Hải Cẩu Dễ Thương Vải 3D Siêu Mịn 50cm Quà Tặng Độc Lạ
@{list_gia_sp_1}                            6000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto create oder Tiki Bút bi
@{list_ma_hang_KV_1}                        ATtikicreateODERcase1
@{thanh_tien_1}                             12000
#case 2 tạo hoá đơn
@{list_SKU_sp_tren_san_2}                   TIKI1102
@{list_ten_sp_tren_san_2}                   GẤU BÔNG set 3 ANH EM NHÀ GẤU
@{list_gia_sp_2}                            14000
@{list_so_luong_sp_2}                       1
@{list_ten_sp_KV_2}                         Auto tạo đơn đặt hàng lỗi Tiki son môi
@{list_ma_hang_KV_2}                        ATtikicreateODERError123
@{thanh_tien_2}                             14000
#case 3 Đồng bộ đơn hàng thành công qau danh sách đơn lỗi

*** Test Cases ***
[Tiki] Tạo sản phẩm Kv khi lần đầu chạy TC trên shop mới
    [Tags]   tiki    Prepare
    [Template]    Tạo hàng hoá KV trên trang Danh mục qua API
    ATtikicreateODERcase1               Auto create oder Tiki Bút bi                auto_test    6000          1000           9999
    ATtikicreateODERError123            Auto tạo đơn đặt hàng lỗi Tiki son môi      auto_test    14000         10000           55465

[Tiki] Đồng bộ đơn hàng qua danh sách lỗi chưa liên kết hàng hoá với KV
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn TIKI và KiotViet
    [Tags]      TIKI    create_oder_tiki_case2     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                          ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                          ${list_ten_sp_tren_san_2}
    Tạo đơn đặt hàng trên sàn Tiki                                                  ${tiki_shop}                            ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                                    ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Kiểm tra messages lỗi trên popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo       Hàng hóa ${list_ten_sp_tren_san_2}[0] (${get_item_id}) chưa liên kết với hàng hóa nào trên KiotViet;
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt                                                 Tiki    ${tiki_shop}    ${list_ten_sp_tren_san_2}[0]
    Liên kết tay sản phẩm trên sàn với sản phẩm KV                                  ${list_ten_sp_tren_san_2}[0]            ${list_ten_sp_KV_2}[0]
    Đóng menu danh sách hàng liên kết
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                              ${ma_dh_kv}
#    Kiểm tra thông tin trên phiếu đặt hàng                                          ${list_ma_hang_KV_2}                    ${list_ten_sp_KV_2}             ${list_so_luong_sp_2}
#                                                                                    ...    ${list_gia_sp_2}                 ${list_gia_sp_2}                ${thanh_tien_2}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       Tạo đơn đặt hàng KHÔNG thành công: ${ma_dh_kv}
                                                                                    ...    ${list_SKU_sp_tren_san_2}[0] (${get_item_id}): chưa xác định trên KiotViet
    [Teardown]    run keywords    Xoá liên kết hàng hoá    ${list_ten_sp_tren_san_2}[0]   AND    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

[Tiki] Tạo đơn đặt hàng trên KV trạng thái processing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]      tiki    create_oder_TIKI_case1     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Tạo đơn đặt hàng trên KV trạng thái queueing
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV
    [Tags]      tiki    create_oder_TIKI_case1     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Huỷ đơn đặt hàng trên KV
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords    Delete customer by Customer Code    ${ma_dh_kv}     AND    close all browsers

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready_to_ship - shipping
    [Documentation]     NOTE: yêu cầu sản phẩm trên sàn có liên kết với hàng hoá trên KV. Đây là TC tạo đơn hàng với trạng thái canceled
    [Tags]      tiki    create_oder_TIKI_case1     smoke      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - handover to partner
    [Tags]      tiki    create_oder_TIKI_case1     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        handover_to_partner
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang giao hàng
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - successful_delivery -complete
    [Tags]      tiki    create_oder_TIKI_case1     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Giao thành công
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        complete
    Chờ đến khi hóa đơn thay đổi trạng thái hoàn thành                      ${ma_hd_kv}                              Hoàn thành
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Hoàn thành                               Giao thành công
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Tags]      tiki    create_oder_TIKI_case1     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        returned
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang chuyển hoàn
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}

Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - handover to partner - returned
    [Tags]      tiki    create_oder_TIKI_case1     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        handover_to_partner
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        returned
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Đang chuyển hoàn
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}

*** Keywords ***
Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng
    [Arguments]    ${invoice_code}
    FOR    ${i}    IN RANGE    5
        ${check}    run keyword and return status    tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng   ${invoice_code}
        exit for loop if    ${check}
        sleep    15s
        run keyword if    '${i}'=='4'    fail    Không tìm thấy đơn đặt hàng lỗi trên popup sync đơn hàng
    END


Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Delete customer by Customer Code    ${ma_kh}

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

Chờ đến khi hóa đơn thay đổi trạng thái hoàn thành
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    6
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái đơn hàng     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        run keyword if    ${i}==5   fail    ${result}
        sleep   10s
    END

Kiểm tra trạng thái đơn hàng và trạng thái vận đơn
    [Arguments]    ${trang_thai_don_hang}    ${trang_thai_van_don}
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}

Tìm hoá đơn trên trang Hoá đơn
    [Arguments]    ${ma_hd_kv}
    FOR     ${i}    IN RANGE    6
        ${check}    run keyword and return status    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        exit for loop if    '${check}'=='True'
        run keyword if   '${i}'=='5'   Fail    Không tìm thấy mã hoá đơn
        sleep   10s
    END

Chờ đến khi đơn hàng thay đổi trạng thái
    [Arguments]    ${ma_dh_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    6
        run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_dh_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái đơn hàng     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        run keyword if    ${i}==5   fail    ${result}
        sleep   10s
    END

Chuyển trạng thái đơn hàng
    [Arguments]    ${get_ma_dh_tiki}    ${input_trangthai_tiki}
    Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${input_trangthai_tiki}

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}

Kiểm tra thông tin trên phiếu đặt hàng
   [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}
    ...     ${list_gia_ban_san_pham}    ${list_thanh_tien}     ${trang_thai}=Phiếu tạm    ${list_giam_gia_san_pham}=0    ${giam_gia}=0
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng                    ${ma_dh_kv}
    Kiểm tra trạng thái đơn hàng                    ${trang_thai}
    Kiểm tra giá trị người nhận                     ${ten_kh}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        ${thanh_pho} - ${khu_vuc}
    Kiểm tra giá trị phường xã                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_kv}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng                  0
    Kiểm tra tổng giá của đơn hàng                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng      0

Tạo đơn đặt hàng trên sàn Tiki
        [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}     get from dictionary    ${info}     ma_dh_tiki
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${thanh_pho}            get from dictionary    ${info}     thanh_pho
    ${khu_vuc}              get from dictionary    ${info}     khu_vuc
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_item_id}          get from dictionary    ${info}     item_id
    set test variable    ${ma_dh_kv}     DHTIKI_${get_ma_dh_tiki}
    set test variable    ${ma_kh}        KHTIKI${get_ma_dh_tiki}
    set test variable    ${ma_hd_Kv}     HDTIKI_${get_ma_dh_tiki}
    set test variable    ${get_ma_dh_tiki}        ${get_ma_dh_tiki}
    set test variable    ${get_item_id}  ${get_item_id}
    set test variable    ${ten_kh}       ${ten_kh}
    set test variable    ${dien_thoai}   ${dien_thoai}
    set test variable    ${dia_chi}      ${dia_chi}
    set test variable    ${phuong_xa}    ${phuong_xa}
    set test variable    ${thanh_pho}    ${thanh_pho}
    set test variable    ${khu_vuc}      ${khu_vuc}
    log to console      Check mã đơn hàng ${ma_dh_kv}

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Tiki     ${tiki_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    6x    30s    Assert order exist succeed    ${ma_dh_kv}


Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
    END

Kiểm tra thông tin khách hàng
    [Arguments]   ${ma_dh_kv}     ${input_dtgh}     ${input_ten_kh}   ${input_diachi}   ${input_thanhpho}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by order code until succeed   ${ma_dh_kv}    ${input_dtgh}    ${input_ten_kh}    ${input_diachi}   ${input_thanhpho} - ${input_khuvuc}    ${input_phuongxa}

Kiểm tra thông tin khách hàng case đơn lỗi
    [Arguments]   ${ma_dh_kv}     ${input_dtgh}     ${input_ten_kh}   ${input_diachi}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by order code until succeed   ${ma_dh_kv}    ${input_dtgh}    ${input_ten_kh}    ${input_diachi}     ${input_khuvuc}    ${input_phuongxa}

Tạo đơn đặt hàng trên sàn Tiki và chuyển trạng thái giao hàng
    [Arguments]    ${input_shop_tiki}  ${list_product_num}   ${product_name}     ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}    ${list_trangthai_tiki}
    ${get_ma_dh_tiki}    Create order Tiki thr API     ${input_shop_tiki}  ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    #chuyển sang trạng thái picking
    Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${list_trangthai_tiki[0]}
    ${ma_dh_kv}   Set Variable    DHTIKI_${get_ma_dh_tiki}
    ${ma_hd_kv}   Set Variable    HDTIKI_${get_ma_dh_tiki}
    ${ma_kh}      Set Variable    KHTIKI${get_ma_dh_tiki}
    Wait Until Keyword Succeeds    5x    40s    Assert order exist succeed    ${ma_dh_kv}
    #chuyển các trạng thái giao hàng
    FOR      ${item_trangthai_tiki}   IN ZIP     ${list_trangthai_tiki}
         Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${item_trangthai_tiki}
    END
    Wait Until Keyword Succeeds    4x    60s    Assert invoice exist succeed     ${ma_hd_kv}
    [Return]    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}

Kiểm tra kết quả tạo đơn hàng và hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}    ${ma_kh}    ${input_tongtienhang}
    Assert values by order code until succeed    ${ma_dh_kv}    ${ma_kh}    3    ${input_tongtienhang}    0    0
    Assert values by invoice code until succeed     ${ma_hd_kv}     ${input_tongtienhang}    ${input_tongtienhang}    ${ma_kh}     0    0     Đang xử lý

Kiểm tra thông tin hoá đơn
    [Arguments]    ${ma_hd_kv}     ${input_dtgh}     ${input_ten_kh}    ${input_sdt}    ${input_diachi}   ${input_thanhpho}    ${input_khuvuc}   ${input_phuongxa}
    Assert delivery info by invoice code until succeed    ${ma_hd_kv}     ${input_dtgh}    ${input_ten_kh}    ${EMPTY}    ${input_diachi}    ${input_thanhpho} - ${input_khuvuc}    ${input_phuongxa}    3    1

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${list_san_pham_san}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Tiki     ${tiki_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}     Chọn hàng liên kết
        run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    END
    Đóng menu danh sách hàng liên kết

Tạo đơn đặt hàng trên sàn Tiki với hàng hoá chưa có liên kết với KV
    [Arguments]     ${input_shop_tiki}    ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${get_ma_dh_tiki}    Create order Tiki thr API by Sku product of Tiki     ${input_shop_tiki}   ${list_product_num}    ${product_name}    ${list_price}     ${list_discount}     ${list_discount_point}     ${ten_kh}     ${dia_chi}   ${thanh_pho}    ${khu_vuc}      ${phuong_xa}   ${dien_thoai}
    ${ma_dh_kv}   Set Variable    DHTIKI_${get_ma_dh_tiki}
    [Return]    ${ma_dh_kv}

Check kết quả Tạo đơn đặt hàng lỗi trên trang đặt hàng với sản phẩm chưa có liên kết với hàng của KV
    [Arguments]    ${ma_dh_kv}    ${item_id}
    FOR    ${i}    IN RANGE    4
        Wait Element And Click    ${button_kvopenSyncSalesChannel}
        Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
        press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
        wait until page finish loading
        ${chk}    run keyword and return status    wait until element is enabled     ${xpath_results_search}
        ${results}    run keyword if    '${chk}'=='True'     get text    ${xpath_results_search}
        ${check}    run keyword and return status    should match regexp      ${results}     Hàng hóa ${ten_san_pham_tren_san_case2}.*chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
        click element   ${button_close_oder_errors}
        exit for loop if   '${check}'=='True'
        sleep    30s
        run keyword if    '${i}'=='3'   failure occurred
    END

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Đồng bộ đơn hàng qua danh sách đặt hàng lỗi
    [Arguments]    ${ma_dh_kv}
    Wait Element And Click    ${button_kvopenSyncSalesChannel}
    Wait Element And Input Text    ${text_box_tim_kiem_theo_ma_dat_hang}    ${ma_dh_kv}
    press keys    ${text_box_tim_kiem_theo_ma_dat_hang}    ENTER
    wait until page finish loading
    wait element and click    ${button_dong_bo_lai}
    wait until page finish loading
    run keyword and ignore error    click element   ${button_close_oder_errors}

Check kết quả tạo đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}    ${ten_hang_hoa_tren_KV}
    FOR    ${i}    IN RANGE    3
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    20s
    END
    Should contain    ${results}    ${ten_hang_hoa_tren_KV}

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Tiki    ${tiki_shop}    ${ten_san_pham_tren_san}