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

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Delete customer by phone number thr API    ${dien_thoai}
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
    run keyword if  '${status}'=='FAIL'  fail    ${result}

Chờ đến khi hóa đơn thay đổi trạng thái hoàn thành
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái đơn hàng     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        sleep   ${retry_interval}
    END
    run keyword if  '${status}'=='FAIL'  fail    Hóa đơn không thay đổi trạng thái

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

Chờ đến khi đơn hàng thay đổi trạng thái
    [Arguments]    ${ma_dh_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_dh_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái đơn hàng     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        sleep   ${retry_interval}
    END
    run keyword if  '${status}'=='FAIL'  Fail    Đơn hàng không thay đổi trạng thái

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
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        exit for loop if    '${check}'=='PASS'
        sleep    ${retry_interval}
    END
    run keyword if  '${check}'=='FAIL'  Fail    Không tìm thấy đơn hàng vừa tạo trên trang Giao dịch đặt hàng