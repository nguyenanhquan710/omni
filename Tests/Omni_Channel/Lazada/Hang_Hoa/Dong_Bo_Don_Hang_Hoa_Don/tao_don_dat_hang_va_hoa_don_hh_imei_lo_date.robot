*** Settings ***
Resource              ../../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource              ../../../../../Web/KiotViet/dang_nhap.robot
Resource              ../../../../../Web/KiotViet/Giao_dich/dat_hang.robot
Resource              ../../../../../Api/api_lazada.robot
Resource              ../../../../../Web/KiotViet/Thiet_Lap/thiet_lap_cua_hang.robot
Resource              ../../../../../Api/api_access.robot
Resource              ../../../../../Api/api_mhbh_dathang.robot
Resource              ../../../../../Web/KiotViet/Giao_dich/hoa_don.robot
Resource              ../../../../../Web/KiotViet/Thiet_Lap/lich_su_thao_tac.robot
Resource              ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource              ../../../../../Common/Lib/common_keywords.robot

Suite Setup           Get BearerToken as suite variable    admin
Suite Teardown        Close all browsers
Test Setup            Check test run condition
Test Teardown         Run keywords
                      ...     Log skip test condition
                      ...     AND   close all browsers

*** Variables ***
#  => NOTE: nếu kiểm tra thấy đơn hàng về trong đơn hàng lỗi, kiểm tra số lượng tồn kho
# => chạy sản phẩm mới tao, thêm mới SKU trên tool https://kvpos.com:55023/    (admin 123)
@{ten_san_pham_tren_san_case_Imei}                              kem nền 2
@{ma_SKU_san_pham_tren_san_case_Imei}                           SPKNPLTN123
@{list_ma_hang_tren_kv_case_Imei}                               ImeiLZDcreatedInvoice14
@{list_ten_san_pham_tren_kv_case_Imei}                          Auto tạo hoá đơn với hàngImei
@{list_so_luong_san_pham}                                       1
@{list_don_gia_san_pham}                                        20000
############# LÔ DATE ############
@{ten_san_pham_tren_san_case_loadte}                            Hoa Tai Nữ Thiên Nga
@{ma_SKU_san_pham_tren_san_case_lodate}                         02468
@{list_ma_hang_tren_kv_case_lodate}                             AutoLodateInvoice4782d
@{list_ten_san_pham_tren_kv_case_lodate}                        Auto Auto tạo hoá đơn với hàng Lô date
@{list_so_luong_san_pham_lodate}                                1
@{list_don_gia_san_pham_lodate}                                 20000
#case hoá đơn lỗi
@{ten_sp_tren_san_lodate}        Kem nền 5
@{ma_SKU_sp_tren_san_lodate}     0011010088    #278484
@{ten_sp_tren_KV_lodate}         Auto đồng bộ hoá đơn lỗi hàng loạt xgbdgw
@{ma_sp_KV_lodate}               AutoInvocedError45772
@{so_luong_sp_lodate}            1
@{so_tien_lodate}                20000

*** Test Cases ***
[Lazada] Tạo hoá đơn Imei ready_to_ship - shipped -shipped_back_success
    [Tags]    omni   order   KOL-1715  lazada    quick     # system    dev     #important
    [Documentation]    NOTE: hàng Imei lô date không xoá dc hoá đơn và đơn hàng nếu trạng thái cuối của hoá đơn là "Đã chuyển hoàn" vì hàng đã trả lại kho
    [Setup]      Tạo Imei ngẫu nhiên cho Hàng hoá Imei qua API      ImeiLZDcreatedInvoice14      10
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng 'Xác nhận vận đơn chuyển hoàn'
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case_Imei}          ${list_ten_san_pham_tren_kv_case_Imei}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case_Imei}       pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_Imei}       ${list_don_gia_san_pham}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                 ${ma_hd_kv}
    Kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo     ${list_ma_hang_tren_kv_case_Imei}[0]: chưa được chọn Serial/IMEI để tạo hóa đơn;
    Chọn imei trên popup Sync Tiki, Lazada, Shopee, Sendo                           1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_Imei}       ${list_don_gia_san_pham}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_Imei}       ${list_don_gia_san_pham}     shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đã chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Hoàn thành     Đã chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv_case_Imei}           ${list_ten_san_pham_tren_kv_case_Imei}    @{list_so_luong_san_pham}     ${list_don_gia_san_pham}
                                                                            ...    0    ${list_don_gia_san_pham}        ${list_don_gia_san_pham}
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đã chuyển hoàn

[Lazada] Tạo hoá đơn hàng Lô date ready_to_ship - shipped - shipped_back_success case tắt tự động chọn hàng lô date
    [Tags]    omni   order   KOL-1716    lazada    quick      #system    dev    #important
    ...    NOTE: hàng Imei lô date không xoá dc hoá đơn và đơn hàng nếu trạng thái cuối của hoá đơn là "Đã chuyển hoàn" vì hàng đã trả lại kho
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Click tắt chức năng 'xác nhận vận đơn chuyển hoàn'
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case_loadte}          ${list_ten_san_pham_tren_kv_case_lodate}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case_lodate}       pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                                 ${ma_hd_kv}
    Kiểm tra messages lỗi trên popup sync hoá đơn tiki, lazada, shopee, sendo     ${list_ma_hang_tren_kv_case_lodate}[0]: chưa xác định Lô/date để tạo hóa đơn;
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo                         1
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đã chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Hoàn thành     Đã chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv_case_lodate}           ${list_ten_san_pham_tren_kv_case_lodate}    @{list_so_luong_san_pham_lodate}     ${list_don_gia_san_pham_lodate}
                                                                            ...    0    ${list_don_gia_san_pham_lodate}        ${list_don_gia_san_pham_lodate}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đã chuyển hoàn

[Lazada] Tạo hoá đơn hàng Lô date ready_to_ship - shipped - shipped_back_success case Bật tự động chọn hàng lô date
    [Tags]    omni   order   KOL-1717   lazada    create_invoice_lazada_case12     #system    dev    #important
    ...    NOTE: hàng Imei lô date không xoá dc hoá đơn và đơn hàng nếu trạng thái cuối của hoá đơn là "Đã chuyển hoàn" vì hàng đã trả lại kho
    Đăng nhập quản lý trên Kiotviet                                         ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                                Lazada
    Mở menu cập nhật kết nối sàn giao dịch                                  ${lazada_shop}
    Bật tính năng đồng bộ đơn hàng
    Click bật chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Click tắt chức năng 'Xác nhận vận đơn chuyển hoàn'
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                               ${ten_san_pham_tren_san_case_loadte}          ${list_ten_san_pham_tren_kv_case_lodate}
    Tạo đơn đặt hàng trên sàn Lazada                                        ${ma_SKU_san_pham_tren_san_case_lodate}       pending
    Chờ đến khi đơn hàng tạo thành công                                     ${ma_dh_kv}
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     ready_to_ship
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn trên trang Hoá đơn                                          ${ma_hd_kv}
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý    Chờ xử lý
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     shipped
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đang giao hàng
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Đang xử lý     Đang giao hàng
    Chuyển trạng thái đơn hàng                                              ${ma_SKU_san_pham_tren_san_case_lodate}       ${list_don_gia_san_pham_lodate}     shipped_back_success
    Chờ đến khi hóa đơn thay đổi trạng thái                                 ${ma_hd_kv}    Đã chuyển hoàn
    Kiểm tra trạng thái đơn hàng và trạng thái vận đơn                      Hoàn thành     Đã chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                                ${list_ma_hang_tren_kv_case_lodate}           ${list_ten_san_pham_tren_kv_case_lodate}    @{list_so_luong_san_pham_lodate}     ${list_don_gia_san_pham_lodate}
                                                                            ...    0    ${list_don_gia_san_pham_lodate}        ${list_don_gia_san_pham_lodate}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                              ${list_ten_san_pham_tren_kv_case_lodate}[0]
    Click vào Lô - hạn sử dụng
    Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'                 ${ma_hd_kv}           Bán hàng
    Đi đến 'Lịch sử thao tác'
    Tìm kiếm nội dung trên 'Lịch sử thao tác'                               ${ma_hd_kv}
    Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác               Tạo hóa đơn ${ma_hd_kv} (cho đơn đặt hàng ${ma_dh_kv})
                                                                            ...    trạng thái: Đang xử lý, trạng thái giao: Chờ xử lý
                                                                            ...    Trạng thái: Chờ xử lý -> Đang giao hàng
                                                                            ...    Trạng thái: Đang giao hàng -> Đã chuyển hoàn

[Lazada] Đồng bộ tất cả hoá đơn cho hàng hoá lô date
    [Documentation]    Đồng bộ lại từng đơn (đồng bộ  pass). Trường hợp không đủ tồn kho, tăng tồn kho và đồng bộ thành công
    [Tags]    omni   order   KOL-1702    lazada    quick     system    dev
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

Kiểm tra thông tin hoá đơn hàng lodate trên trang 'Danh mục'
    [Arguments]     @{thong_tin_can_kiem_tra}
    ${check}    Lấy thông tin thẻ kho của lô hàng đầu tiên trong danh sách
    should contains    ${check}    @{thong_tin_can_kiem_tra}
    Đóng thông tin thẻ kho

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    FOR    ${i}    IN RANGE    ${retry}
        sleep    ${retry_interval}
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}

    END
    run keyword if    '${check}'=='False'    Fail    Không tìm được hoá đơn lỗi trên popup sync hoá đơn

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        Đi đến trang 'hoá đơn'
        Filter hóa đơn có trạng thái không giao được
        Filter hóa đơn có trạng thái đã hủy
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
    END
    run keyword if    '${status}'=='FAIL'    Fail    Hóa đơn không thay đổi trạng thái

Kiểm tra nội dung thông tin tạo đơn trên lịch sử thao tác
    [Arguments]     @{noi_dung_can_check}
    ${check}    Lấy nội dung thông tin trên 'Lịch sử thao tác' theo tên nhân viên          ${account}
    should contains     ${check}     @{noi_dung_can_check}

Tìm hoá đơn trên trang Hoá đơn
    [Arguments]    ${ma_hd_kv}
    FOR     ${i}    IN RANGE    ${retry}
        sleep   ${retry_interval}
        ${check}    run keyword and return status    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        exit for loop if    '${check}'=='True'
    END
    run keyword if    '${check}'=='False'    Fail    Không tìm thấy mã hoá đơn

Kiểm tra trạng thái đơn hàng và trạng thái vận đơn
    [Arguments]    ${trang_thai_don_hang}    ${trang_thai_van_don}
    Kiểm tra trạng thái đơn hàng                                 ${trang_thai_don_hang}
    Kiểm tra trạng thái giao trên hóa đơn                        ${trang_thai_van_don}

Chuyển trạng thái đơn hàng
    [Arguments]    ${list_sku}    ${list_price}    ${status}
    Update status order Lazada    ${order_number}      ${list_sku}    ${list_price}     ${ten_kh}   ${dien_thoai}    ${dia_chi}    ${phuong_xa}   ${status}

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    ${retry}    evaluate    ${retry}+1
    ${check}    run keyword and return status    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}
    run keyword if    '${check}'=='False'    fail   Không tạo đơn hàng thành công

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
    ${ma_kh}   Get customer code by ma dh frm API                ${ma_dh_kv}
    Kiểm tra giá trị mã đặt hàng trên hóa đơn                    ${ma_dh_kv}
    Kiểm tra giá trị tên khách hàng trên hóa đơn                 ${ma_kh} - ${ten_kh}
    Kiểm tra giá trị người nhận trên hóa đơn                     ${ten_kh}${SPACE}
    Kiểm tra giá trị điện thoại trên hóa đơn                     ${dien_thoai}
    Kiểm tra giá trị địa chỉ trên hóa đơn                        ${dia_chi}
    Kiểm tra giá trị khu vực trên hóa đơn                        Việt Nam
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

Xoá liên kết hàng hoá
    [Arguments]     ${ten_san_pham_tren_san}
    Đi đến 'Thiết lập cửa hàng'
    xoá hàng hoá liên kết trên sàn và KV    Lazada    ${lazada_shop}    ${ten_san_pham_tren_san}