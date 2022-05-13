*** Settings ***
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_hanghoa.robot
Resource           ../../../../../Api/api_shopee.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_mhbh_dathang.robot

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition

*** Variables ***
#case 1 tạo đơn đặt hàng
@{list_ten_san_pham_tren_san}                       Muối sấy Ngọc Yến
@{list_sku_san_pham}                                MSNY1
@{list_ma_hang_tren_kv}                             taoDonHangShopee147
@{list_ten_san_pham_tren_kv}                        auto create_oder_shopee_case1 son moi
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            100000
@{list_gia_ban_san_pham}                            100000
@{list_giam_gia_san_pham}                           0
@{list_thanh_tien}                                  100000
${giam_gia}                                         0
#case 3 đồng bộ đơn hàng qua danh sách đơn lỗi
${ten_san_pham_tren_san_oder_erorr}                 ÁO THUN BÉ ÁO HẠNH PHÚC CHERRY
@{list_ma_SKU_sna_pham_tren_san_case_oder_error}    SP9796146894429
@{list_so_luong_san_pham_case_oder_erorr}           2
@{list_gia_san_pham_case_oder_erorr}                100000
${ten_san_pham_KV_case_invoice}                     Auto oder erorr case nước hoa

*** Test Cases ***
[Shopee] Tạo đơn đặt hàng cho hàng hóa thường
    [Tags]    omni       KOL-1646   shopee   smoke   dev   system
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_ban_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

[Shopee] Huỷ đơn đặt hàng cho hàng hóa thường
    [Tags]    omni        KOL-1670   shopee    system    dev   quick
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_ban_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Update order status cancelled Shopee thr API                    ${shopee_shop}   ${ma_dh}    CANCELLED
    Chờ đến khi đơn hàng hủy thành công                             ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin đơn hàng trên Kiotviet                       Đã hủy
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái COMPLETED - LOGISTICS_DELIVERY_DONE
    [Tags]    omni        KOL-1647   shopee   smoke   dev   system
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}    ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái hóa đơn                                       ${shopee_shop}   ${ma_dh}       READY_TO_SHIP       LOGISTICS_REQUEST_CREATED
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Chờ xử lý
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Chờ xử lý
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       SHIPPED             LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       TO_CONFIRM_RECEIVE  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}       COMPLETED           LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Giao thành công
    ${response}    Lấy thông tin hóa đơn    ${ma_hd}
    ${get_trang_thai}   get value from json      ${response.json()}     $..DeliveryDetail.Status
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Giao thành công
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                       ${ma_hd}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác       Đồng bộ trạng thái hóa đơn (${ma_hd})   Vận đơn: Trạng thái: Đang giao hàng -> Giao thành công
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái CANCELLED - LOGISTICS_DELIVERY_FAILED
<<<<<<< HEAD
    [Tags]   KOL-1671   shopee   system    quick
=======
    [Tags]    omni       KOL-1672   shopee   system    quick
>>>>>>> develop
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}    ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái hóa đơn                                       ${shopee_shop}   ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Chờ xử lý
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Chờ xử lý
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    SHIPPED      LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE     LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    CANCELLED    LOGISTICS_DELIVERY_FAILED
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang chuyển hoàn
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang chuyển hoàn
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                       ${ma_hd}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác       Đồng bộ trạng thái hóa đơn (${ma_hd})   Vận đơn: Trạng thái: Đang giao hàng -> Đang chuyển hoàn
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

[Shopee] Tạo hóa đơn cho hàng hóa thường có trạng thái TO_CONFIRM_RECEIVE - LOGISTICS_DELIVERY_DONE
<<<<<<< HEAD
    [Tags]    KOL-1672    shopee   system    quick
=======
    [Tags]    omni        shopee   system    quick
>>>>>>> develop
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_ten_san_pham_tren_san}    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}   ${list_sku_san_pham}   ${list_so_luong_san_pham}    ${list_gia_ban_san_pham}    ${giam_gia}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Chuyển trạng thái hóa đơn                                       ${shopee_shop}   ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Chờ xử lý
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Chờ xử lý
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    SHIPPED      LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Đang giao hàng
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE     LOGISTICS_DELIVERY_DONE
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Giao thành công
    Kiểm tra thông tin hóa đơn trên Kiotviet                        Đang xử lý      Giao thành công
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                       ${ma_hd}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác       Đồng bộ trạng thái hóa đơn (${ma_hd})   Vận đơn: Trạng thái: Đang giao hàng -> Giao thành công
    [Teardown]    Run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

[Shopee] Đồng bộ đơn hàng thành công qua danh sách lỗi
    [Documentation]    case1: Hàng hóa chưa được liên kết     expect: 1: Đơn hiển thị trong DS đơn lỗi
    ...    case2: liên kết hàng hoá với hàng trên KV      expect: đơn được đồng bộ thành công qua danh sách lỗi
    [Tags]    omni        KOL-1673     shopee      quick    smoke
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    #case 1
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                            Shopee
    Mở menu cập nhật kết nối sàn giao dịch                                              ${shopee_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                              ${ten_san_pham_tren_san_oder_erorr}
    Tạo đơn đặt hàng trên sàn shopee                                                    ${shopee_shop}   ${list_ma_SKU_sna_pham_tren_san_case_oder_error}
                                                                                        ...       ${list_so_luong_san_pham_case_oder_erorr}    ${list_gia_san_pham_case_oder_erorr}    0
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo     ${ma_dh_kv}    ${get_item_id}
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    #CASE 2
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt                                                      Shopee    ${shopee_shop}    ${ten_san_pham_tren_san_oder_erorr}
    Liên kết tay sản phẩm trên sàn với sản phẩm KV                                       ${ten_san_pham_tren_san_oder_erorr}     ${ten_san_pham_KV_case_invoice}
    Đóng menu danh sách hàng liên kết
    # đồng bộ đơn qua danh sách lỗi
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn đặt hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo     ${ma_dh_kv}    ${get_item_id}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND
    ...     close all browsers

*** Keywords ***
Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Chuyển trạng thái hóa đơn
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Kiểm tra thông tin hóa đơn trên Kiotviet
    [Arguments]    ${trang_thai_don_hang}   ${trang_thai_van_don}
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
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}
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

Chờ đến khi hoá đơn được tạo thành công
    [Arguments]    ${ma_hd_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Kiểm tra hoá đơn tạo thành công    ${ma_hd_kv}

Chờ đến khi đơn hàng thay đổi trạng thái
    [Arguments]    ${ma_dh_kv}     ${trang_thai}=4
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert values by status    ${ma_dh_kv}     ${trang_thai}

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
    run keyword if    '${status}'=='FAIL'    fail    Hóa đơn không thay đổi trạng thái

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${ten_san_pham_tren_san}
    ${check_text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${ten_san_pham_tren_san}
    ${check}    run keyword and return status    should contain     ${check_text}    Chọn hàng liên kết
    run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chờ đến khi đơn hàng hủy thành công
    [Arguments]    ${ma_dh_kv}     ${trang_thai}=4
    ${retry}    evaluate    ${retry}+1
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert values by status    ${ma_dh_kv}     4

Kiểm tra thông tin đơn hàng trên Kiotviet
    [Arguments]    ${trang_thai}=Phiếu tạm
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
    ...     ${list_ten_san_pham_tren_kv}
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

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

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
    ${ma_hd}      catenate    HDSPE_${get_ma_dh_shopee}
    set test variable   ${ma_dh}        ${get_ma_dh_shopee}
    set test variable   ${ma_dh_kv}     ${ma_dh_kv}
    set test variable   ${ma_hd}        ${ma_hd}
    set test variable   ${get_item_id}  ${item_id}
    set test variable   ${ma_kh}        ${ma_kh}
    set test variable   ${ten_kh}       ${ten_kh}
    set test variable   ${dien_thoai}   ${dien_thoai}
    set test variable   ${dia_chi}      ${dia_chi}
    set test variable   ${phuong_xa}    ${phuong_xa}
    log to console     Check mã đơn hàng ${ma_dh_kv}
    Call shopee webhook create order    ${get_ma_dh_shopee}    READY_TO_SHIP

Hủy đơn đặt hàng trên shopee
    Call shopee webhook create order    ${ma_dh}    CANCELLED

Tìm kiếm đơn đặt hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo
    [Arguments]    ${ma_dh_kv}    ${item_id}
    FOR    ${i}    IN RANGE    ${retry}
        run keyword and ignore error    Tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng    ${ma_dh_kv}
        ${chk}    run keyword and return status    wait until element is enabled     ${xpath_results_search}
        ${results}    run keyword if    '${chk}'=='True'     get text    ${xpath_results_search}
        ${check}    run keyword and return status    should contains      ${results}     Hàng hóa - Item variation name (${item_id}) chưa liên kết với hàng hóa nào trên KiotViet;    ${ma_dh_kv}
        exit for loop if   '${check}'=='True'
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    Không tìm được đơn hàng trên danh sách đồng bộ đơn lỗi Tiki, Lazada, Shopee, Sendo

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}