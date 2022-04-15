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

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Variables ***
#case 1 tạo đơn đặt hàng Lô date
@{list_SKU_sp_tren_san_1}                   TEST01
@{list_ten_sp_tren_san_1}                   Gấu bông Pokemon Gấu Trúc Nekkoala
@{list_gia_sp_1}                            10000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto Tiki Tạo đơn hàng và hoá đơn hàng lô date loại 2344
@{list_ma_hang_KV_1}                        AutoLodateTikiInvoice7885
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
[Tiki] Đồng bộ tất cả hoá đơn qua danh sách lỗi hàng lô date
    [Documentation]
    [Tags]       tiki    KOL-1826     system      dev        quick
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                      ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${list_SKU_sp_tren_san_1}    ${list_ten_sp_KV_1}
    Tạo đơn đặt hàng trên sàn Tiki                                                  ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                                 ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}           don_hang=ma_dh_kv_1
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_1}
    Chuyển trạng thái đơn hàng                                                  ${get_ma_dh_tiki}                        ready_to_ship
    Tạo mã hoá đơn theo mã đơn hàng                                             ma_hd_kv_1
    Đi đến trang 'hoá đơn'
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_1}
    Kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo               ${list_ma_hang_KV_1}[0]: chưa xác định Lô/date để tạo hóa đơn;
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn Tiki                                                  ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                                    ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}           don_hang=ma_dh_kv_2
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_2}
    Chuyển trạng thái đơn hàng                                                  ${get_ma_dh_tiki}                        ready_to_ship
    Đi đến trang 'hoá đơn'
    Tạo mã hoá đơn theo mã đơn hàng                                             ma_hd_kv_2
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_2}
    Kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo               ${list_ma_hang_KV_1}[0]: chưa xác định Lô/date để tạo hóa đơn;
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm hoá đơn lỗi theo tên hoặc mã hàng hoá                                   ${list_SKU_sp_tren_san_1}[0]
    Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                         2
    click đồng bộ tất cả đơn hàng
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    #đơn đầu tiên đã chọn lô sẽ đồng bộ thành công, đơn 2 vẫn nằm trong danh sách lỗi
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                       ${ma_dh_kv_loi_1}
    Kiểm tra thông tin hoá đơn trên Kiotviet lodate                             ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                                    ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_dh_kv_loi_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_dh_kv_2}    ${ma_dh_kv_loi_1}

[Tiki] Lô date Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    KOL-1828     system      dev    quick
    [Setup]      run keyword and ignore error    Tạo Imei ngẫu nhiên cho Hàng hoá Imei qua API      AutoTikiTaoImeiInvoce145       10
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Lô date Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    KOL-1829     system      dev    quick
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                              ${ma_hd_kv}

[Tiki] Lô date Tắt tự động chọn lodate khi tạo hoá đơn
    [Documentation]    NOTE: Tắt tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    KOL-1830     system      dev    quick
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}             ${ma_hd_kv}

[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    KOL-1831     system      dev    quick
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn KHÔNG thành công: ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv}) lý do:
                                                                            ...    ${list_ma_hang_KV_2}[0]: là sản phẩm serial/imei
                                                                            ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})     trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Imei Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Documentation]    NOTE: bật tự động chọn lô date khi tạo hoá đơn
    [Tags]      tiki    KOL-1832     system      dev    quick
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn KHÔNG thành công: ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv}) lý do:
                                                                            ...    ${list_ma_hang_KV_2}[0]: là sản phẩm serial/imei
                                                                            ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng     Trạng thái: Đang lấy hàng -> Đã lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng     Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

*** Keywords ***
Kiểm tra thông tin hoá đơn trên Kiotviet lodate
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

Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    ${ma_dh_kv_loi_2}    wait element and get text    (${label_ma_don_hang_loi})[2]
    set test variable    ${ma_dh_kv_loi_2}    ${ma_dh_kv_loi_2}

Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    ${ma_dh_kv_loi_1}    wait element and get text    (${label_ma_don_hang_loi})[1]
    set test variable    ${ma_dh_kv_loi_1}    ${ma_dh_kv_loi_1}

Tạo mã hoá đơn theo mã đơn hàng
    [Arguments]     ${hoa_don}=hoa_don
    set test variable   ${${hoa_don}}      ${ma_hd_kv}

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
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
        sleep    ${retry_interval}
    END
    run keyword if  '${check}'=='False'     fail    Không tìm được hoá đơn lỗi trên popup sync hoá đơn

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
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    run keyword and return status    tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng   ${invoice_code}
        exit for loop if    ${check}
        sleep    ${retry_interval}
    END
    run keyword if  '${check}'=='False'     Fail    Không tìm thấy đơn đặt hàng lỗi trên popup sync đơn hàng

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    close browser

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        sleep   ${retry_interval}
    END
    run keyword if  '${status}'=='FAIL'  Fail    Hóa đơn không thay đổi trạng thái

Kiểm tra trạng thái đơn hàng và trạng thái vận đơn
    [Arguments]    ${trang_thai_don_hang}    ${trang_thai_van_don}
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}

Tìm hoá đơn trên trang Hoá đơn
    [Arguments]    ${ma_hd_kv}
    FOR     ${i}    IN RANGE    ${retry}
        ${check}    run keyword and return status    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        exit for loop if    '${check}'=='True'
        sleep   ${retry_interval}
    END
    run keyword if  '${check}'=='False'  Fail    Không tìm thấy mã hoá đơn

Chuyển trạng thái đơn hàng
    [Arguments]    ${get_ma_dh_tiki}    ${input_trangthai_tiki}
    Update status delivery in Tiki order        ${get_ma_dh_tiki}    ${input_trangthai_tiki}

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}

Tạo đơn đặt hàng trên sàn Tiki
    [Arguments]    ${input_shop_tiki}    ${list_sku_san_pham}     ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}    ${don_hang}=ma_dh_kv
    ${info}    Tạo đơn đặt hàng sàn Tiki     ${input_shop_tiki}    ${list_sku_san_pham}   ${list_ten_san_pham}    ${list_gia_san_pham}    ${list_so_luong_san_pham}
    ${get_ma_dh_tiki}     get from dictionary    ${info}     ma_dh_tiki
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${thanh_pho}            get from dictionary    ${info}     thanh_pho
    ${khu_vuc}              get from dictionary    ${info}     khu_vuc
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_item_id}          get from dictionary    ${info}     item_id
    set test variable    ${${don_hang}}     DHTIKI_${get_ma_dh_tiki}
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
    log to console      Check mã đơn hàng ${${don_hang}}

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
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}