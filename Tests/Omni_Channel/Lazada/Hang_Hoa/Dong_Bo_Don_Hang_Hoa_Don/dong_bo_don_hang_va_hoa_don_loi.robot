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
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Api/api_hanghoa.robot
Resource           ../../../../../Common/Lib/common_keywords.robot
Resource

Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition

*** Variables ***
#NOTE: check mã SKU trên https://kvpos.com:55023/ nếu mã SKU chưa tồn tại thì thêm SKU cho sản phẩm thì mới tạo được đơn hàng (chú ý giá sản phẩm)
#case không đủ tồn
@{ten_sp_tren_san_1}        Auto invoice case thú bông xinh
@{ma_SKU_sp_tren_san_1}     BSXAuto1234
@{ten_sp_tren_KV_1}         Auto tao Oder Invoice LZD lỗi không đủ tồn kho hh thường
@{ma_sp_KV_1}               taoOrderInvoice478596LZD
@{so_luong_sp_1}            1
@{so_tien_1}                10000
#case không liên kết hh
@{list_ten_san_pham_tren_san_case_oder_erorr}       pinano đồ chơi cho bé gái
@{ma_SKU_san_pham_tren_san_case_oder_erorr}         piano1211
@{list_ma_hang_tren_kv_case_oder_erorr}             GHDT0011autoOderEr
@{list_ten_san_pham_tren_kv_case_oder_erorr}        auto LZD đồng bộ đơn hàng lỗi case 1
@{list_so_luong_san_pham_case_oder_erorr}           1
@{list_don_gia_san_pham_case_oder_erorr}            20000
#case hoá đơn lỗi
@{ten_sp_tren_san_lodate}        Kem nền 5
@{ma_SKU_sp_tren_san_lodate}     0011010088    #278484
@{ten_sp_tren_KV_lodate}         Auto đồng bộ hoá đơn lỗi hàng loạt xgbdgw
@{ma_sp_KV_lodate}               AutoInvocedError45772
@{so_luong_sp_lodate}            1
@{so_tien_lodate}                20000

*** Test Cases ***
[Lazada] Đồng bộ đơn hàng thành công qua danh sách lỗi khi chưa liên kết hh giữa sàn và KV
    [Documentation]    CASE: Chưa có liên kết hàng hoá giữa hàng trên sàn LAZADA và KiotViet
    [Tags]     KOL-1651  lazada   quick     system    dev
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}          ${account}          ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                          ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV                          ${list_ten_san_pham_tren_san_case_oder_erorr}
    Tạo đơn đặt hàng trên sàn Lazada                                                ${ma_SKU_san_pham_tren_san_case_oder_erorr}    pending
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Kiểm tra messages lỗi trên popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo       Hàng hóa (${ma_SKU_san_pham_tren_san_case_oder_erorr}[0]) chưa liên kết với hàng hóa nào trên KiotViet;
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Thiết lập cửa hàng'
    Tìm kiếm hàng hoá trên sàn tmdt                                                 Lazada    ${lazada_shop}    ${list_ten_san_pham_tren_san_case_oder_erorr}[0]
    Liên kết tay sản phẩm trên sàn với sản phẩm KV                                  ${list_ten_san_pham_tren_kv_case_oder_erorr}[0]
    Đóng menu danh sách hàng liên kết
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                          ${list_ma_hang_tren_kv_case_oder_erorr}             ${list_ten_san_pham_tren_kv_case_oder_erorr}    ${list_so_luong_san_pham_case_oder_erorr}
                                                                                    ...    ${list_don_gia_san_pham_case_oder_erorr}         ${list_don_gia_san_pham_case_oder_erorr}
                                                                                    ...    ${list_don_gia_san_pham_case_oder_erorr}
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Xoá liên kết hàng hoá                   ${list_ten_san_pham_tren_san_case_oder_erorr}[0]
     ...    AND    Delete order frm Order code             ${ma_dh_kv}    AND    close browser

[Lazada] Đồng bộ đơn hàng thành công qua danh sách lỗi khi không đủ tồn
    [Tags]     KOL-1700	    lazada    system    dev
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}                          ${account}                      ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                          ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_sp_tren_san_1}                ${ten_sp_tren_KV_1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${ten_sp_tren_KV_1}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        0
    Tạo đơn đặt hàng trên sàn Lazada                                                ${ma_SKU_sp_tren_san_1}             pending
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${ten_sp_tren_KV_1}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${ten_sp_tren_KV_1}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        1000
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv}
    Click đồng bộ đơn hàng lỗi
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv}
    Kiểm tra thông tin trên phiếu đặt hàng                                          ${ma_sp_KV_1}                       ${ten_sp_tren_KV_1}
                                                                                    ...    ${so_luong_sp_1}             ${so_tien_1}
                                                                                    ...    ${so_tien_1}                 ${so_tien_1}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                                       ${ma_dh_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác                       Tạo đơn đặt hàng: ${ma_dh_kv} từ đơn đặt hàng trên ${lazada_shop}
                                                                                    ...    Tạo đơn đặt hàng KHÔNG thành công: ${ma_dh_kv}
                                                                                    ...    ${ten_sp_tren_KV_1}[0]: Đặt hàng quá số lượng cho phép
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete order frm Order code    ${ma_dh_kv}    AND    close browser

[Lazada] Đồng bộ tất cả đơn đặt hàng khi không đủ tồn cho cho hàng hoá thường
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    [Tags]     KOL-1701    lazada    quick     system    dev
    Đăng nhập quản lý trên Kiotviet                                                 ${web_url}                          ${account}                      ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                        Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                          ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                       ${ten_sp_tren_san_1}                ${ten_sp_tren_KV_1}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${ten_sp_tren_KV_1}[0]
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        0
    Tạo đơn đặt hàng trên sàn Lazada                                                ${ma_SKU_sp_tren_san_1}             pending         don_hang=ma_dh_kv_1
    Đi đến trang 'đặt hàng'
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_1}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${ten_sp_tren_KV_1}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn Lazada                                                ${ma_SKU_sp_tren_san_1}              pending         don_hang=ma_dh_kv_2
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_2}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${ten_sp_tren_KV_1}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                                  ${ten_sp_tren_KV_1}[0]
    Tính số lượng đặt hàng                                                           1
    Chọn cập nhật hàng hóa
    Thay đổi giá trị tồn kho                                                        ${so_luong}     #đơn 1 đặt 5, đơn 2 đặt 20, tồn kho 10 sẽ đồng bộ được đơn 1, đơn 2 lỗi
    Đi đến trang 'đặt hàng'
    mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm đơn đặt hàng lỗi theo tên hoặc mã hàng hoá                                  ${ma_SKU_sp_tren_san_1}[0]
    Click đồng bộ tất cả đơn hàng
    Đóng popup sync đơn hàng tiki, lazada, shopee, sendo
    #tìm kiếm đơn hàng thành công đơn 1
    Tìm kiếm đơn hàng theo mã phiếu đặt                                             ${ma_dh_kv_2}
    Kiểm tra giá trị mã đặt hàng                                                    ${ma_dh_kv_2}
    Kiểm tra tổng số lượng của đơn hàng                                             ${so_luong_sp_1}[0]
    #đơn 2 vẫn nằm trong danh sách lỗi vì không đủ tồn
    Mở popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng                                   ${ma_dh_kv_1}
    kiểm tra messages lỗi trên popup sync đơn đặt hàng tiki, lazada, shopee, sendo     ${ten_sp_tren_KV_1}[0]: Đặt hàng quá số lượng cho phép
    Đóng popup Sync đơn hàng Tiki, Lazada, Shopee, Sendo
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete order frm Order code    ${ma_dh_kv_2}
    ...     AND    close all browsers

[Lazada] Đồng bộ tất cả hoá đơn cho hàng hoá lô date
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    [Tags]     KOL-1702    lazada    quick     system    dev
    Đăng nhập quản lý trên Kiotviet                                             ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                    Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                      ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                                   ${ten_sp_tren_san_lodate}    ${ten_sp_tren_KV_lodate}
    Tạo đơn đặt hàng trên sàn Lazada                                            ${ma_SKU_sp_tren_san_lodate}       pending    don_hang=ma_dh_kv_1
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_1}
    Chuyển trạng thái đơn hàng                                                  ${ma_SKU_sp_tren_san_lodate}       ${so_tien_lodate}     ready_to_ship
    Tạo mã hoá đơn theo mã đơn hàng                                             ma_hd_kv_1
    Đi đến trang 'hoá đơn'
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_1}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tạo đơn đặt hàng trên sàn Lazada                                            ${ma_SKU_sp_tren_san_lodate}       pending    don_hang=ma_dh_kv_2
    Chờ đến khi đơn hàng tạo thành công                                         ${ma_dh_kv_2}
    Chuyển trạng thái đơn hàng                                                  ${ma_SKU_sp_tren_san_lodate}       ${so_tien_lodate}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tạo mã hoá đơn theo mã đơn hàng                                             ma_hd_kv_2
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_hd_kv_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm hoá đơn lỗi theo tên hoặc mã hàng hoá                                   ${ma_SKU_sp_tren_san_lodate}[0]
    Lấy tên mã đơn hàng (hoá đơn) đầu tiên trong danh sách đơn lỗi
    Lấy tên mã đơn hàng (hoá đơn) thứ hai trong danh sách đơn lỗi
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                         1
    click đồng bộ tất cả đơn hàng
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    #đơn đầu tiên đã chọn lô sẽ đồng bộ thành công, đơn 2 vẫn nằm trong danh sách lỗi
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                       ${ma_dh_kv_loi_1}
    Mở popup sync đơn hàng tiki, lazada, shopee, sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                     ${ma_dh_kv_loi_2}
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    [Teardown]    run keywords
    ...     Log skip test condition
    ...     AND    Delete order frm Order code                   ${ma_dh_kv_1}
     ...    AND    close all browsers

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

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
    END
    run keyword if    '${check}'=='False'   FAIL    KHông tìm thấy hoá đơn lỗi trên popup sync hoá đơn

Kiểm tra thông tin hoá đơn trên Kiotviet
    [Arguments]    ${list_ma_hang_tren_kv}    ${list_ten_san_pham_tren_kv}     ${list_so_luong_san_pham}     ${list_don_gia_san_pham}    ${list_giam_gia_san_pham}
    ...     ${list_gia_ban_san_pham}     ${list_thanh_tien}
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

Thay đổi giá trị tồn kho
    [Arguments]    ${so_luong}
    Nhập giá trị tồn kho    ${so_luong}
    Lưu thay đổi hàng hóa

Tính số lượng đặt hàng
    [Arguments]    ${so_luong_old}
    ${status}    ${KH_dat}    run keyword and ignore error    Lấy số lượng hàng khách hàng đã đặt
    ${so_luong_old}    convert to integer    ${so_luong_old}
    ${KH_dat}    set variable if   '${status}'=='FAIL'   0    ${KH_dat}
    ${KH_dat}     convert to integer    ${KH_dat}
    ${so_luong}    evaluate    ${so_luong_old}+${KH_dat}
    set test variable    ${so_luong}    ${so_luong}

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
    run keyword if    '${check}'=='FAIL'   Fail    Đơn hàng không thay đổi trạng thái

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    10x    15s    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    fail   Không tạo đơn hàng thành công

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
    [Arguments]    ${list_sku_san_pham}    ${oder_status}    ${don_hang}=ma_dh_kv
    ${info}     Tạo đơn đặt hàng Lazada qua API     ${list_sku_san_pham}    ${oder_status}
    ${order_number}     get from dictionary    ${info}     ma_dh_lazada
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    ${get_oder_id}    Get order id by order number thr API    ${order_number}
    ${ma_dh_kv}   Set Variable    DHLZD_${get_oder_id}
    ${ma_hoa_don_kv}   Set Variable    HDLZD_${get_oder_id}.1
    set test variable       ${${don_hang}}      ${ma_dh_kv}
    set test variable       ${dien_thoai}       ${dien_thoai}
    set test variable       ${dia_chi}          ${dia_chi}
    set test variable       ${phuong_xa}        ${phuong_xa}
    set test variable       ${ma_hd_kv}         ${ma_hoa_don_kv}
    set test variable       ${ten_kh}           ${ten_kh}
    set test variable       ${order_number}     ${order_number}
    set test variable       ${ma_dh}            ${get_oder_id}
    log to console          check mã đơn hàng ${ma_dh_kv}

Tìm đơn hàng vừa đặt trên trang Giao dịch đặt hàng
    [Arguments]    ${ma_phieu_dat_hang}
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    ${results}    run keyword and ignore error    Tìm kiếm đơn hàng theo mã phiếu đặt    ${ma_phieu_dat_hang}
        run keyword if    '${check}'=='PASS'    exit for loop
    END
    run keyword if    '${check}'=='FAIL'    fail   Không Tìm thấy đơn hàng nào trên trang đặt hàng

Kiểm tra chưa tồn tại liên kết hàng hoá giữa sàn và KV
    [Arguments]    ${list_san_pham_san}
    ${length}     Get Length    ${list_san_pham_san}
    FOR    ${index}      IN RANGE    ${length}
        ${text}    Tìm kiếm hàng hoá trên sàn TMDT     Lazada     ${lazada_shop}    ${list_san_pham_san[${index}]}
        ${check}    run keyword and return status    should contain     ${text}     Chọn hàng liên kết
        run keyword if     '${check}'=='False'    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    END
    Đóng menu danh sách hàng liên kết

Tìm đơn đặt hàng lỗi trên popup Sync đơn hàng
    [Arguments]    ${invoice_code}
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    run keyword and return status    tìm kiếm đơn đặt hàng lỗi theo mã đặt hàng   ${invoice_code}
        exit for loop if    ${check}
        sleep    ${retry_interval}
    END
    run keyword if     '${check}'=='False'      Fail    Không tìm thấy đơn đặt hàng lỗi trên popup sync đơn hàng

Liên kết tay sản phẩm trên sàn với sản phẩm KV
    [Arguments]    ${ten_san_pham_kv}
    Wait Element And Click    ${textbox_chon_hang_lien_ket}
    wait element and input text    ${input_chon_hang_lien_ket}    ${ten_san_pham_kv}
    wait until page finish loading
    press keys    ${input_chon_hang_lien_ket}    ENTER
    wait until page finish loading

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}