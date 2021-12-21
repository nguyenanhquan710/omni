*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../Api/api_hanghoa.robot
Resource           ../../../../Api/api_shopee.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../Api/api_access.robot
Resource           ../../../../Api/api_mhbh_dathang.robot
Resource           ../../../../Common/Lib/common_keywords.robot
Resource           ../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers

*** Variables ***
#case 1 tạo đơn đặt hàng với hàng lodate
${ten_san_pham_tren_san_case_lodate}                    Sữa rửa mặt 146887
@{list_sku_san_pham_tren_san_case_lodate}               SP00909146887
######### check thông tin tạo đơn hàng case lodate
@{list_ma_hang_tren_kv_case_lodate}                     lodateCreateOder457
@{list_ten_san_pham_tren_kv_case_lodate}                Tạo đơn hàng lodate shopee sản phẩm 1
@{list_so_luong_san_pham_case_lodate}                   1
@{list_don_gia_san_pham_case_lodate}                    30000
@{list_giam_gia_san_pham_case_lodate}                   0
@{list_gia_ban_san_pham_case_lodate}                    30000
@{list_thanh_tien_case_lodate}                          30000
# case 2 tạo đơn đặt hàng imie
${ten_san_pham_tren_san_case_Imei}                      tất chân cho bé nam
@{list_sku_san_pham_tren_san_case_Imei}                 SKU94410281
########### check thông tin tạo đơn hàng case Imei
@{list_ma_hang_tren_kv_case_Imei}                       hangimei4788    # Chú ý số lượng tồn kho hàng imie
@{list_ten_san_pham_tren_kv_case_Imei}                  tạo đơn hàng imei auto case oder hoặc invoces
@{list_so_luong_san_pham_case_Imei}                     1
@{list_don_gia_san_pham_case_Imei}                      25000
@{list_giam_gia_san_pham_case_Imei}                     0
@{list_gia_ban_san_pham_case_Imei}                      25000
@{list_thanh_tien_case_Imei}                            25000

*** Test Cases ***
Tạo đơn đặt hàng trên sàn Shopee với hàng lodate
    [Documentation]    TẠO ĐƠN ĐẶT HÀNG
    [Tags]    shopee_Synch_Lodate_Case1    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                       ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                    ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                    ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${ma_dh} trên Shopee    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo đơn đặt hàng trên sàn Shopee với hàng Imei
    [Documentation]    Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV
    [Tags]    shopee_Synch_Imei_Case1    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_imei}    ${list_ten_san_pham_tren_kv_case_Imei}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                       ${list_ma_hang_tren_kv_case_Imei}    ${list_ten_san_pham_tren_kv_case_Imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}    ${list_giam_gia_san_pham_case_Imei}
                                                                                    ...    ${list_gia_ban_san_pham_case_Imei}    ${list_thanh_tien_case_Imei}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${ma_dh} trên Shopee    giá trị: 25,000    ${list_ma_hang_tren_kv_case_Imei}[0]
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Huỷ đơn đặt hàng với hàng Imei
    [Documentation]
    [Tags]    oder_cancel_case_imei    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_imei}    ${list_ten_san_pham_tren_kv_case_Imei}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_imei}     ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Update order status cancelled Shopee thr API                                    ${shopee_shop}   ${ma_dh}    CANCELLED  LOGISTICS_READY
    Chờ đến khi đơn hàng hủy thành công                                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                       ${list_ma_hang_tren_kv_case_Imei}    ${list_ten_san_pham_tren_kv_case_Imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}    ${list_giam_gia_san_pham_case_Imei}
                                                                                    ...    ${list_gia_ban_san_pham_case_Imei}    ${list_thanh_tien_case_Imei}    trang_thai=Đã hủy
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Huỷ đơn đặt hàng với hàng Lodate
    [Tags]    oder_cancel_case_lodate    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Update order status cancelled Shopee thr API                                    ${shopee_shop}   ${ma_dh}    CANCELLED  LOGISTICS_READY
    Chờ đến khi đơn hàng hủy thành công                                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                                       ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                    ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                    ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}    trang_thai=Đã hủy
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${ma_dh} trên Shopee    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]
    [Teardown]    run keywords    Delete order frm Order code    ${ma_dh_kv}    AND    close all browsers

Tạo Hoá đơn với hàng Imei có trạng thái Shipped -To confirm receive - Completed
    [Documentation]    TẠO ĐƠN ĐẶT HÀNG xong chuyển trạng thái  READY_TO_SHIP -> LOGISTICS_READY để tạo hoá đơn. Tuy nhiên hoá đơn vẫn nằm trong danh sách đơn lỗi
    ...    tại vì đối với hàng Imei cần phải chọn imei bằng tay thì mới có thể tạo được hoá đơn
    ...    Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV
    [Tags]    shopee_Synch_Imei_invoice_Case1    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_imei}    ${list_ten_san_pham_tren_kv_case_Imei}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP   LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                         ${ma_hd_kv}
    Kiểm tra messages lỗi trên popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo       ${list_ma_hang_tren_kv_case_Imei}[0]: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo                           1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                           ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý    Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}   SHIPPED   LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       COMPLETED           LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                        ${list_ma_hang_tren_kv_case_Imei}    ${list_ten_san_pham_tren_kv_case_Imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}    ${list_giam_gia_san_pham_case_Imei}
                                                                                    ...    ${list_gia_ban_san_pham_case_Imei}    ${list_thanh_tien_case_Imei}    	Đang xử lý
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})     giá trị: 25,000    ${list_ma_hang_tren_kv_case_Imei}[0]
    ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo Hoá đơn với hàng Imei có trạng thái Shipped -To confirm receive - Canceled
    [Documentation]    TẠO ĐƠN ĐẶT HÀNG xong chuyển trạng thái  READY_TO_SHIP -> LOGISTICS_READY để tạo hoá đơn. Tuy nhiên hoá đơn vẫn nằm trong danh sách đơn lỗi
    ...    tại vì đối với hàng Imei cần phải chọn imei bằng tay thì mới có thể tạo được hoá đơn
    ...    Tạo đơn đặt hàng trên sàn shopee với sản phẩm đã liên kết với hàng của KV
    [Tags]    shopee_Synch_Imei_invoice_Case1    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                      ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_san_pham_tren_san_case_imei}    ${list_ten_san_pham_tren_kv_case_Imei}[0]
    Tạo đơn đặt hàng trên sàn shopee                                                ${shopee_shop}     ${list_sku_san_pham_tren_san_case_imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}
    Chờ đến khi đơn hàng tạo thành công                                             ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP   LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                         ${ma_hd_kv}
    Kiểm tra messages lỗi trên popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo       ${list_ma_hang_tren_kv_case_Imei}[0]: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo                           1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                           ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý    Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}   SHIPPED   LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       CANCELLED    LOGISTICS_DELIVERY_FAILED
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                        ${list_ma_hang_tren_kv_case_Imei}    ${list_ten_san_pham_tren_kv_case_Imei}
                                                                                    ...    ${list_so_luong_san_pham_case_Imei}    ${list_don_gia_san_pham_case_Imei}    ${list_giam_gia_san_pham_case_Imei}
                                                                                    ...    ${list_gia_ban_san_pham_case_Imei}    ${list_thanh_tien_case_Imei}    	Đang xử lý
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})     giá trị: 25,000    ${list_ma_hang_tren_kv_case_Imei}[0]
    ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo hoá đơn với hàng lodate trạng thái Shipped -To confirm receive - Complete
    [Documentation]    TẠO hoá đơn khi bật chức năng tự động chọn hàng lô date khi tạo hoá đơn, hoá đơn được tạo sẽ vào danh sách đơn thành công
    [Tags]    shopee_Synch_Lodate_Case2    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                  ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'                                ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý    Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}   SHIPPED   LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       COMPLETED           LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Giao thành công
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Giao thành công
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}     	Đang xử lý
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Click vào Lô - hạn sử dụng
    Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'                 ${ma_hd_kv}           Bán hàng
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo hoá đơn với hàng lodate trạng thái Shipped -To confirm receive - Canceled
    [Documentation]    TẠO hoá đơn khi bật chức năng tự động chọn hàng lô date khi tạo hoá đơn, hoá đơn được tạo sẽ vào danh sách đơn thành công
    [Tags]    shopee_Synch_Lodate_Case2    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                  ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'                                ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý    Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}   SHIPPED   LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       CANCELLED    LOGISTICS_DELIVERY_FAILED
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}     	Đang xử lý
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Click vào Lô - hạn sử dụng
    Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'                 ${ma_hd_kv}           Bán hàng
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo hoá đơn với hàng lodate trạng thái Shipped -To confirm receive
    [Documentation]    TẠO hoá đơn khi bật chức năng tự động chọn hàng lô date khi tạo hoá đơn, hoá đơn được tạo sẽ vào danh sách đơn thành công
    [Tags]    shopee_Synch_Lodate_Case2    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                  ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'                                ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý    Chờ xử lý
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}   SHIPPED   LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                                         ${ma_hd_kv}        Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                              Đang xử lý      Đang giao hàng
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}     	Đang xử lý
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo hoá đơn với hàng lodate thành công khi bật chức năng tự động chọn hàng lô date
    [Documentation]    TẠO hoá đơn khi bật chức năng tự động chọn hàng lô date khi tạo hoá đơn, hoá đơn được tạo sẽ vào danh sách đơn thành công
    [Tags]    shopee_Synch_Lodate_Case2    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                  ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'                                ${ma_hd_kv}
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}     	Đang xử lý
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Click vào Lô - hạn sử dụng
    Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'                 ${ma_hd_kv}           Bán hàng
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

Tạo hoá đơn với hàng lodate thành công khi tắt chức năng tự động chọn hàng lô date
    [Documentation]    TẠO hoá đơn khi TẮT chức năng tự động chọn hàng lô date khi tạo hoá đơn, hoá đơn được tạo sẽ vào dnah sách đơn lỗi
    [Tags]    shopee_Synch_Lodate_Case3    system    dev
    [Setup]    Đăng nhập quản lý trên Kiotviet                                  ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                      ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_san_pham_tren_san_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Tạo đơn đặt hàng trên sàn shopee                                            ${shopee_shop}     ${list_sku_san_pham_tren_san_case_lodate}     ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                                  ${shopee_shop}    ${ma_dh}    READY_TO_SHIP    LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv}
    Kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo   ${list_ma_hang_tren_kv_case_lodate}[0]: chưa xác định Lô/date để tạo hóa đơn;
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                         1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'                                ${ma_hd_kv}
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_tren_kv_case_lodate}    ${list_ten_san_pham_tren_kv_case_lodate}
                                                                                ...    ${list_so_luong_san_pham_case_lodate}    ${list_don_gia_san_pham_case_lodate}    ${list_giam_gia_san_pham_case_lodate}
                                                                                ...    ${list_gia_ban_san_pham_case_lodate}    ${list_thanh_tien_case_lodate}    	Đang xử lý
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       admin    Đồng bộ Shopee
    ...    Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})    giá trị: 30,000    ${list_ma_hang_tren_kv_case_lodate}[0]    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
   [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn    ${ma_hd_kv}    ${ma_dh_kv}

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

Kiểm tra trạng thái đơn hàng và trạng thái vận đơn
    [Arguments]    ${trang_thai_don_hang}    ${trang_thai_van_don}
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'
    [Arguments]     @{thong_tin_can_kiem_tra}
    ${check}    Lấy thông tin thẻ kho của lô hàng đầu tiên trong danh sách
    should contains    ${check}    @{thong_tin_can_kiem_tra}
    Đóng thông tin thẻ kho

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên               admin
    should contains     ${check}     @{noi_dung_can_check}

Chờ đến khi đơn hàng hủy thành công
    [Arguments]    ${ma_dh_kv}     ${trang_thai}=4
    Wait Until Keyword Succeeds    10x    30s    Assert values by status    ${ma_dh_kv}     4

Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}    ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}     ${list_thanh_tien}    ${trang_thai}=Phiếu tạm
    ${giam_gia}    evaluate    0
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng trên hóa đơn                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng trên hóa đơn                 ${ma_kh}
    Kiểm tra trạng thái đơn hàng trên hóa đơn                    ${trang_thai}
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}
    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        ${dia_chi}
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

Kiểm tra thông tin đơn hàng trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}    ${list_so_luong_san_pham}    ${list_don_gia_san_pham}
    ...    ${list_giam_gia_san_pham}    ${list_gia_ban_san_pham}    ${list_thanh_tien}    ${giam_gia}=0    ${trang_thai}=Phiếu tạm
    ${tong_so_luong}    evaluate    0
    ${tong_tien_hang}   evaluate    0
    ${length}   get length    ${list_so_luong_san_pham}
    FOR    ${index}    IN RANGE    ${length}
        ${tong_so_luong}    evaluate    ${tong_so_luong}+${list_so_luong_san_pham[${index}]}
        ${tong_tien_hang}   evaluate    ${tong_tien_hang}+${list_gia_ban_san_pham[${index}]}*${list_so_luong_san_pham[${index}]}
    END
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}
    Kiểm tra giá trị mã đặt hàng                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng                 ${ma_kh}
    Kiểm tra trạng thái đơn hàng                    ${trang_thai}
    Kiểm tra giá trị người nhận                     ${ten_kh}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        ${dia_chi}
    Kiểm tra giá trị phường xã                      ${phuong_xa}
    Kiểm tra danh sách hàng hóa trong đơn hàng
    ...     ${list_ma_hang_tren_kv}
    ...     ${list_ten_san_pham_tren_KV}
    ...     ${list_so_luong_san_pham}
    ...     ${list_don_gia_san_pham}
    ...     ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}
    ...     ${list_thanh_tien}
    Kiểm tra tổng số lượng của đơn hàng             ${tong_so_luong}
    Kiểm tra tổng tiền hàng của đơn hàng            ${tong_tien_hang}
    Kiểm tra giảm giá của đơn hàng                  ${giam_gia}
    Kiểm tra tổng giá của đơn hàng                  ${tong_cong}
    Kiểm tra số tiền khách đã trả của đơn hàng      0

Tìm hoá đơn hàng lodate trên trang 'Hoá đơn'
    [Arguments]    ${ma_hd_kv}
    FOR    ${i}    IN RANGE    5
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm hoá đơn trên trang 'Hoá đơn'    ${ma_hd_kv}
        run keyword if    '${check}'=='PASS'    exit for loop
        RUN KEYWORD IF    '${i}'=='4'   Không tìm được hoá đơn cho hàng lodate trên trang Hoá đơn
        sleep    15s
    END

Teardown cho Tạo đơn hàng và Hoá đơn
    [Arguments]    ${ma_hd_kv}    ${ma_dh_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    close all browsers

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    4
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
        sleep    15s
        run keyword if    '${i}'=='3'    Không tìm được hoá đơn lỗi trên popup sync hoá đơn
    END

Chuyển trạng thái đơn hàng
    [Arguments]    ${input_shop_shopee}    ${get_ma_dh_shopee}    ${input_trang_thai_dh_1}    ${input_trang_thai_dh_2}
    Update order status Shopee thr API    ${input_shop_shopee}   ${get_ma_dh_shopee}    ${input_trang_thai_dh_1}    ${input_trang_thai_dh_2}

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${hang_tren_san}    ${ten_hang_KV}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${hang_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    ${ten_hang_KV}
    run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${ten_hang_KV}     ${ten_hang_KV}
    Đóng menu danh sách hàng liên kết

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    7x    30s    Assert order exist succeed    ${ma_dh_kv}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     ${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}    ${giam_gia}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${ma_dh_kv}   Catenate    DHSPE_${get_ma_dh_shopee}
    ${ma_kh}      Catenate    KHSPE${get_ma_dh_shopee} - ${ten_kh}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    set test variable   ${ma_hd_kv}     HDSPE_${get_ma_dh_shopee}

