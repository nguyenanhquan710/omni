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
#case 1 tạo đơn đặt hàng Lô date
@{list_SKU_sp_tren_san_1}                   KINH01
@{list_ten_sp_tren_san_1}                   Kính Ngố Giả Cận Siêu Hot KM01 - Đen
@{list_gia_sp_1}                            10000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto Tiki Tạo đơn hàng và hoá đơn hàng lô date
@{list_ma_hang_KV_1}                        AutoLodateTikiInvoice2134
@{thanh_tien_1}                             20000
#case 2 tạo đơn Imei
@{list_SKU_sp_tren_san_2}                   SK111
@{list_ten_sp_tren_san_2}                   Gấu bông Chú bò chăm chỉ- Gấu bông hoạt hình- Gấu bông cho bé
@{list_gia_sp_2}                            10000
@{list_so_luong_sp_2}                       1
@{list_ten_sp_KV_2}                         Auto Tạo đơn hàng hoá đơn Imei Tiki
@{list_ma_hang_KV_2}                        AutoTikiTaoImeiInvoce145
@{thanh_tien_2}                             10000
#case 3 Đồng bộ đơn hàng thành công qau danh sách đơn lỗi

*** Test Cases ***
[Tiki] Tạo sản phẩm Kv khi lần đầu chạy TC trên shop mới lô date
    [Tags]   tiki    Prepare
    [Template]    Tạo sản phẩm Lô date trên KV
    AutoLodateTikiInvoice2134     Auto Tiki Tạo đơn hàng và hoá đơn hàng lô date    auto_test    10000    1000     Lô 1

[Tiki] Lô date Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    create_oder_TIKI_case7     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Lô date Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    create_oder_TIKI_case8     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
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
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}

[Tiki] Lô date Tắt tự động chọn lodate khi tạo hoá đơn
    [Documentation]    NOTE: Tắt tự động chọn lô date khi tạo hoá đơn
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_1}               ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       picking
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                 ${ma_hd_kv}
    kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo    ${list_ma_hang_KV_1}[0]: chưa xác định Lô/date để tạo hóa đơn;
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                     ${list_so_luong_sp_1}[0]
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                              Đang lấy hàng
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn KHÔNG thành công: ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    ${list_ma_hang_KV_1}[0]: là sản phẩm lô/hạn
                                                                            ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}

[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    create_oder_TIKI_case7     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_2}               ${list_ten_sp_KV_2}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                            ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       picking
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                 ${ma_hd_kv}
    kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo    ${list_ma_hang_KV_2}[0]: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo                   1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_2}                    ${list_ten_sp_KV_2}             ${list_so_luong_sp_2}
                                                                            ...    ${list_gia_sp_2}                 ${list_gia_sp_2}                ${thanh_tien_2}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    create_oder_TIKI_case7     system      dev
    [Setup]    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                  ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${list_ten_sp_tren_san_2}               ${list_ten_sp_KV_2}
    Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_2}       ${list_ten_sp_tren_san_2}
                                                                            ...    ${list_gia_sp_2}                 ${list_so_luong_sp_2}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                       picking
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                 ${ma_hd_kv}
    kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo    ${list_ma_hang_KV_2}[0]: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo                   1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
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
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_2}                    ${list_ten_sp_KV_2}             ${list_so_luong_sp_2}
                                                                            ...    ${list_gia_sp_2}                 ${list_gia_sp_2}                ${thanh_tien_2}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

*** Keywords ***
Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}
    ...     ${list_gia_ban_san_pham}     ${list_thanh_tien}        ${list_giam_gia_san_pham}=0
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
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}
    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        ${thanh_pho} - ${khu_vuc}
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

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    4
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
        sleep    15s
        run keyword if    '${i}'=='3'    Fail    Không tìm được hoá đơn lỗi trên popup sync hoá đơn
    END

Tạo sản phẩm Imie trên KV
    [Arguments]    ${ui_product_code}    ${ten_sp}    ${ten_nhom}    ${gia_ban}    ${gia}    ${serialnums}    ${total_nums}
    ${get_product_id}    Add imei product thr API    ${ui_product_code}    ${ten_sp}    ${ten_nhom}    ${gia_ban}
    Import serial numbers in dev env    ${get_product_id}    ${gia}    ${serialnums}    ${total_num}

Tạo sản phẩm Lô date trên KV
    [Arguments]    ${ui_product_code}    ${tensp}    ${tennhom}    ${giaban}    ${gianhap}    ${sum_soluong}    ${tenlo}
    ${get_product_id}    Add lodate product thr API    ${ui_product_code}    ${tensp}    ${tennhom}    ${giaban}
    ${get_user_id}    Get User ID
    ${date}    Get Current Date
    ${hsd}=    Add Time To Date    ${date}    30 days
    import Lot for prd    ${get_product_id}    ${sum_soluong}    ${tenlo}    ${hsd}    ${gianhap}    ${get_user_id}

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
    close browser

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
    FOR    ${i}    IN RANGE    4
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
        sleep    15s
        run keyword if    '${i}'=='3'    fail    Không tìm thấy đơn hàng vừa tạo trên trang Giao dịch đặt hàng
    END

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${list_san_pham_san}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Tiki     ${tiki_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}     Chọn hàng liên kết
        run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    END
    Đóng menu danh sách hàng liên kết

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Tiki    ${tiki_shop}    ${ten_san_pham_tren_san}