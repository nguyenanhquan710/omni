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
Resource           ../../../../../Common/Lib/common_keywords.robot

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition

*** Variables ***
#  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
@{ten_san_pham_tren_san_case1}                      búp bê công chúa
@{ma_SKU_san_pham_tren_san_case1}                   abc13579
@{list_ma_hang_tren_kv}                             AutoTaoODER1234478
@{list_ten_san_pham_tren_kv}                        Auto tạo đơn hàng cho LZD acnd 47
@{list_so_luong_san_pham}                           1
@{list_don_gia_san_pham}                            20000
#check mã sản phẩm trên https://kvpos.com:55023/ khi tạo đơn hàng với sản phẩm mới vì có thể gây confic giá sản phẩm

*** Test Cases ***
[Lazada] Tạo hàng hoá trên KV cho testcase chạy lần đầu tại môi trường mới
    [Tags]    lazada     SET_PREPARE
    Tạo hàng hoá KV trên trang Danh mục qua API     AutoTaoODER1234478    Auto tạo đơn hàng cho LZD acnd 47       auto_test    20000    10000    9999

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái pending
    [Tags]     KOL-1652    lazada    smoke     dev
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}                    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}           pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_tren_kv}                     ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}
                                                                            ...    ${list_don_gia_san_pham}             ${list_don_gia_san_pham}        ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${ma_dh} trên Lazada
    [Teardown]    run keywords    Delete order frm Order code               ${ma_dh_kv}     AND    close all browsers

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái packed
    [Tags]     	KOL-1704    lazada    create_oder_lazada_case2     dev    system
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}                    ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}           pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}           ${list_don_gia_san_pham}        packed
    Đi đến trang 'đặt hàng'
    Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng                      ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_tren_kv}                     ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}
                                                                            ...    ${list_don_gia_san_pham}             ${list_don_gia_san_pham}        ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng ${ma_dh} trên Lazada
    [Teardown]    run keywords    Delete order frm Order code               ${ma_dh_kv}     AND    close all browsers

[Lazada] Tạo đơn đặt hàng trên KV với sản phẩm thường trạng thái canceled
    [Tags]     KOL-1705    lazada    quick     dev    system
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case1}                ${list_ten_san_pham_tren_kv}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case1}       pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case1}       ${list_don_gia_san_pham}        canceled
    Đi đến trang 'đặt hàng'
    Chọn filter 'Đã hủy'
    Chờ đến khi đơn hàng thay đổi trạng thái                                ${ma_dh_kv}                             Đã hủy
    Kiểm tra thông tin trên phiếu đặt hàng                                  ${list_ma_hang_tren_kv}                 ${list_ten_san_pham_tren_kv}    @{list_so_luong_san_pham}
                                                                            ...    ${list_don_gia_san_pham}         ${list_don_gia_san_pham}        ${list_don_gia_san_pham}
                                                                            ...    trang_thai=Đã hủy
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn KHÔNG thành công: HDLZD_${ma_dh} (cho đơn đặt hàng: ${ma_dh_kv})
                                                                            ...    lý do: đơn đặt hàng đã hủy trên Lazada
    [Teardown]    run keywords    Delete order frm Order code               ${ma_dh_kv}     AND    close all browsers

*** Keywords ***
Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}

Chờ đến khi đơn hàng thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái đơn hàng     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
    END
    run keyword if    '${status}'=='FAIL'   Fail    Đơn hàng không thay đổi trạng thái

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    Fail     Không tạo đơn hàng thành công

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
    Kiểm tra giá trị người nhận                     ${ten_kh}${SPACE}
    Kiểm tra giá trị điện thoại                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ                        ${dia_chi}
    Kiểm tra giá trị khu vực                        Việt Nam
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

Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
    END
    run keyword if    '${check}'=='FAIL'    Fail    Không Tìm thấy đơn hàng nào trên trang đặt hàng