*** Settings ***
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource           ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../../Web/KiotViet/dang_nhap.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource           ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/quan_ly_thu_khac.robot
Resource           ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource           ../../../../../Api/api_hanghoa.robot
Resource           ../../../../../Api/api_shopee.robot
Resource           ../../../../../Api/api_access.robot
Resource           ../../../../../Api/api_mhbh_dathang.robot

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition
*** Variables ***
@{list_sku_san_pham_1}                        SP00909291365    # tên sp trên sàn Sữa rửa mặt 291365
@{list_so_luong_san_pham_1}                   2
@{list_gia_san_pham_1}                        80000
${tro_gia_shopee_1}                           0
@{tong_tien_don_1}                            165000
@{list_ma_hang_KV_1}                          AutoShopee4725dfr
@{list_ten_sp_KV_1}                           auto trợ giá shopee andvj ahsbg gans
*** Test Cases ***
Kiểm tra đồng bộ trợ giá shopee
#    [Tags]   KOL-case    shopee     new       system      live    dev    important
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn Giao dịch
    Bật thu khác khi bán hàng
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}     ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_1}    ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}     ${tro_gia_shopee_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin trợ giá đơn hàng                             ${tro_gia_shopee_1}
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}   ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Đi đến trang 'hoá đơn'
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd}        Chờ xử lý
    Kiểm tra thông tin hoá đơn trên Kiotviet                        ${list_ma_hang_KV_1}    ${list_ten_sp_KV_1}     2    ${list_gia_san_pham_1}
                                                                    ...         0           ${list_gia_san_pham_1}       ${tong_tien_don_1}
    Kiểm tra thông tin trợ giá hoá đơn                              ${tro_gia_shopee_1}
#    Đi đến 'Quản lý thu khác'

Kiểm tra phí Shopee
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
#    Đi đến 'Thiết lập cửa hàng'
#    Chọn Giao dịch
#    Bật thu khác khi bán hàng
#    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
#    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}     ${list_ten_sp_KV_1}
#    Đi đến trang 'đặt hàng'
#    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_1}    ${list_so_luong_san_pham_1}
#                                                                    ...    ${list_gia_san_pham_1}     ${tro_gia_shopee_1}
#    Tạo các loại phí trả đối tác giao hàng                          ${ma_dh}    2000        2000           2000
#                                                                    ...         2000        2000
#    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Đi đến trang 'hoá đơn'
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                            HDSPE_KOL1642416840156
    Kiểm tra thông tin các loại phí trả đối tác giao hàng            Phí vận chuyển: -2000     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
*** Keywords ***
Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        sleep   ${retry_interval}
    END
    run keyword if    '${status}'=='FAIL'    fail    Hóa đơn không thay đổi trạng thái

Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}    @{list_giam_gia_san_pham}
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

Kiểm tra liên kết hàng hoá giữa sàn và KV
    [Arguments]     ${list_san_pham_san}    ${list_san_pham_kv}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Shopee     ${shopee_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}    ${list_san_pham_kv[${index}]}
        run keyword if     '${check}'=='False'    Liên kết hàng hóa với sản phẩm trên kiotviet     ${list_san_pham_san[${index}]}     ${list_san_pham_kv[${index}]}
        Đóng menu danh sách hàng liên kết
    END
Chuyển trạng thái đơn hàng
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${check}    run keyword and return status       Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}
    run keyword if      '${check}'=='False'         FAIL    Đơn hàng không được tạo thành công

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}     ${tro_gia_shopee}    ${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}    ${giam_gia}    ${tro_gia_shopee}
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