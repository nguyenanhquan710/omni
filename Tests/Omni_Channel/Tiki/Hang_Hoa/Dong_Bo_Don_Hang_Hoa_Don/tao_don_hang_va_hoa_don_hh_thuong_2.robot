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
Resource           tao_don_hang_va_hoa_don_hh_thuong_kw.robot
Resource           ../../../../../Common/Lib/common_keywords.robot

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Test Cases ***
test4487
     Tạo đơn đặt hàng trên sàn Tiki                                          ${tiki_shop}                            ${list_SKU_sp_tren_san_1}       ${list_ten_sp_tren_san_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_so_luong_sp_1}
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - handover to partner
    [Tags]      tiki    create_oder_TIKI_case6     system      dev     important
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        handover_to_partner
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
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - successful_delivery -complete
    [Tags]      tiki    quick          system      dev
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        successful_delivery
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}                              Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Giao thành công
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        complete
    Chờ đến khi hóa đơn thay đổi trạng thái hoàn thành                      ${ma_hd_kv}                              Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý                               Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                            ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Đang lấy hàng
                                                                            ...    Trạng thái: Đã lấy hàng -> Đang giao hàng
                                                                            ...    Trạng thái: Đang lấy hàng -> Đã lấy hàng
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn                                  ${ma_dh_kv}                             ${ma_hd_kv}

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - shipping - returned
    [Tags]      tiki    quick          system      dev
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

[Tiki] Chuyển trạng thái đơn từ picking - packaging - finished_packing - ready to ship - handover to partner - returned
    [Tags]      tiki    create_oder_TIKI_case9     system      dev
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
    Chuyển trạng thái đơn hàng                                              ${get_ma_dh_tiki}                        handover_to_partner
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