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
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Common/Lib/common_keywords.robot

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition

*** Variables ***
#case 1 tạo đơn đặt hàng Lô date
@{list_SKU_sp_tren_san_1}                   KINH01
@{list_ten_sp_tren_san_1}                   Kính Ngố Giả Cận Siêu Hot KM01 - Đen
@{list_gia_sp_1}                            10000
@{list_so_luong_sp_1}                       2
@{list_ten_sp_KV_1}                         Auto Tiki Tạo đơn hàng và hoá đơn hàng lô date
@{list_ma_hang_KV_1}                        AutoLodateTikiInvoice2134
@{thanh_tien_1}                             20000
#case 3 Đồng bộ đơn hàng thành công qua danh sách đơn lỗi case chưa liên kết hàng hoá
@{list_SKU_sp_tren_san_2}                   TIKI1102
@{list_ten_sp_tren_san_2}                   GẤU BÔNG set 3 ANH EM NHÀ GẤU
@{list_gia_sp_2}                            14000
@{list_so_luong_sp_2}                       1
@{list_ten_sp_KV_2}                         Auto tạo đơn đặt hàng lỗi Tiki son môi
@{list_ma_hang_KV_2}                        ATtikicreateODERError123
@{thanh_tien_2}                             14000
#case hh thường ko đủ tồn
@{list_SKU_sp_tren_san_3}                   TIKI1301
@{list_ten_sp_tren_san_3}                   Thú Bông Gấu Trúc Panda Em Út Siêu Dễ Thương - 20cm
@{list_gia_sp_3}                            20000
@{list_so_luong_sp_3}                       1
@{list_ten_sp_KV_3}                         Auto Tiki tạo đơn hàng ko đủ tồn 41sf
@{list_ma_hang_KV_3}                        autoTiki234OderErr
@{thanh_tien_3}                             40000

*** Test Cases ***
Tạo hàng hoá KV lần đầu chạy TC
    [Documentation]    note: CHỈ CHẠY 1 LẦN Ở shop mới chưa có sản phẩm, nếu đã có sản phẩm trên shop đó rồi TC sẽ fail vì không tạo đc hàng hoá
    [Tags]    Prepare    dev    live
#   mã hh                               tên sp                                          nhóm         giá bán        giá vốn         tồn kho
    Tạo hàng hoá KV trên trang Danh mục qua API
    ...    autoTiki234OderErr               Auto Tiki tạo đơn hàng ko đủ tồn 41sf                 auto_test    20000          10000           999          #Tiki

[Tiki] Đồng bộ đơn hàng qua danh sách lỗi chưa liên kết hàng hoá với KV
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn TIKI và KiotViet
    [Tags]      tiki    KOL-1824     smoke    dev    quick    system   important
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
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
    Kiểm tra thông tin trên phiếu đặt hàng                                          ${list_ma_hang_KV_2}                    ${list_ten_sp_KV_2}             ${list_so_luong_sp_2}
                                                                                    ...    ${list_gia_sp_2}                 ${list_gia_sp_2}                ${thanh_tien_2}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       Tạo đơn đặt hàng KHÔNG thành công: ${ma_dh_kv}
                                                                                    ...    ${list_SKU_sp_tren_san_2}[0] (${get_item_id}): chưa xác định trên KiotViet
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Xoá liên kết hàng hoá    ${list_ten_sp_tren_san_2}[0]
    ...     AND    Delete order frm Order code    ${ma_dh_kv}    AND    close browser

[Tiki] Đồng bộ đơn hàng thành công qua danh sách lỗi khi không đủ tồn
    [Documentation]
    [Tags]     tiki    KOL-1825     system      dev        quick
    Đăng nhập quản lý trên Kiotviet    ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Tiki
    Mở menu cập nhật kết nối sàn giao dịch                                          ${tiki_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${list_SKU_sp_tren_san_3}               ${list_ten_sp_KV_3}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ma_hang_KV_3}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        0
    Tạo đơn đặt hàng trên sàn Tiki                                                  ${tiki_shop}                            ${list_SKU_sp_tren_san_3}       ${list_ten_sp_tren_san_3}
                                                                                    ...    ${list_gia_sp_3}                 ${list_so_luong_sp_3}           don_hang=ma_dh_kv_1
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_1}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_sp_KV_3}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn Tiki                                                  ${tiki_shop}                            ${list_SKU_sp_tren_san_3}       ${list_ten_sp_tren_san_3}
                                                                                    ...    ${list_gia_sp_3}                 ${list_so_luong_sp_3}           don_hang=ma_dh_kv_2
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_1}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_sp_KV_3}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${list_ten_sp_KV_3}[0]
    Tính số lượng đặt hàng                                                           1
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        ${so_luong}     #đơn 1 đặt 5, đơn 2 đặt 20, tồn kho 10 sẽ đồng bộ được đơn 1, đơn 2 lỗi
    Đi đến trang 'đặt hàng'
    mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm đơn đặt hàng lỗi theo tên hoặc mã hàng hoá                                  ${list_SKU_sp_tren_san_3}[0]
    Click đồng bộ tất cả đơn hàng
    Đóng popup sync đơn hàng tiki, lazada, shopee, sendo
    #tìm kiếm đơn hàng thành công đơn 1
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv_1}
    Kiểm tra giá trị mã đặt hàng                                                    ${ma_dh_kv_1}
    Kiểm tra tổng số lượng của đơn hàng                                             ${list_so_luong_sp_3}[0]
    #đơn 2 vẫn nằm trong danh sách lỗi vì không đủ tồn
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_2}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${list_ten_sp_KV_3}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete order frm Order code    ${ma_dh_kv_1}
    ...     AND    close all browsers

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
    Kiểm tra thông tin hoá đơn trên Kiotviet                                    ${list_ma_hang_KV_1}                    ${list_ten_sp_KV_1}             ${list_so_luong_sp_1}
                                                                                    ...    ${list_gia_sp_1}                 ${list_gia_sp_1}                ${thanh_tien_1}
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_dh_kv_loi_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Teardown cho tạo hoá đơn     ${ma_dh_kv_2}    ${ma_dh_kv_loi_1}

*** Keywords ***
Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    ${ma_dh_kv_loi_2}    wait element and get text    (${label_ma_don_hang_loi})[2]
    set test variable    ${ma_dh_kv_loi_2}    ${ma_dh_kv_loi_2}

Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    ${ma_dh_kv_loi_1}    wait element and get text    (${label_ma_don_hang_loi})[1]
    set test variable    ${ma_dh_kv_loi_1}    ${ma_dh_kv_loi_1}

Tạo mã hoá đơn theo mã đơn hàng
    [Arguments]     ${hoa_don}=hoa_don
    set test variable   ${${hoa_don}}      ${ma_hd_kv}

Kiểm tra tổng số lượng của đơn hàng
    [Arguments]    ${tong_so_luong}
    ${text}     wait element and get text    ${label_tong_so_luong}
    should be equal as strings     ${text}      ${tong_so_luong}

Tính số lượng đặt hàng
    [Arguments]    ${so_luong_old}
    ${status}    ${KH_dat}    run keyword and ignore error    Lấy số lượng hàng khách hàng đã đặt
    ${so_luong_old}    convert to integer    ${so_luong_old}
    ${KH_dat}    set variable if   '${status}'=='FAIL'   0    ${KH_dat}
    ${KH_dat}     convert to integer    ${KH_dat}
    ${so_luong}    evaluate    ${so_luong_old}+${KH_dat}
    set test variable    ${so_luong}    ${so_luong}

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

Thay đổi giá trị tồn kho
    [Arguments]    ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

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
    run keyword if  '${check}'=='False'  Fail    Không tìm được hoá đơn lỗi trên popup sync hoá đơn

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
    run keyword if  '${check}'=='False'  Fail    Không tìm thấy đơn đặt hàng lỗi trên popup sync đơn hàng

Teardown cho tạo hoá đơn
    [Arguments]    ${ma_dh_kv}    ${ma_hd_kv}
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Delete customer by Customer Code    ${ma_kh}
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
    
Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'  exit for loop
        sleep    ${retry_interval}
    END
    run keyword if  '${check}'=='FAIL'    Fail    Không tìm thấy đơn hàng vừa tạo trên trang Giao dịch đặt hàng