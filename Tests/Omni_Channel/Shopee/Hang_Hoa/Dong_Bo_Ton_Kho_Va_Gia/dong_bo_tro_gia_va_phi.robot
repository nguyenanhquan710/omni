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
Resource           ../../../../../Web/KiotViet/Hang_Hoa/danh_muc.robot
Resource           ../../../../../Resources/Environment_Data/Image_Data/image_direct_path.robot
#
Suite Setup        Get BearerToken as suite variable    admin
Suite Teardown     Close all browsers
Test Setup         Check test run condition
*** Variables ***
@{list_sku_san_pham_1}                        SP00909291365    # tên sp trên sàn Sữa rửa mặt 291365
@{list_so_luong_san_pham_1}                   2
@{list_gia_san_pham_1}                        80000
${tro_gia_shopee_1}                           5000
@{tong_tien_don_1}                            160000
@{list_ma_hang_KV_1}                          AutoShopee4725dfr
@{list_ten_sp_KV_1}                           auto trợ giá shopee andvj ahsbg gans
#CASE Đồng bộ phí qua danh sách lỗi hàng lô date
@{list_sku_san_pham_2}                        SP002974    # tên sp trên sàn SP002974 SP002974 SP002974
@{list_so_luong_san_pham_2}                   2
@{list_gia_san_pham_2}                        20000
@{list_ten_sp_KV_2}                           AUTO SHOPEE FEE kiểm tra phí dtgh lodate
#Đăng bán sản phẩm 1 ghành hàng
${ten_sp_KV_3}                                Auto Đăng bán sản phẩm 1 nghành hàng
${ma_hang_sp_KV_3}                            AUTOsHOPE74s8gq
${nghanh_hang_san_pham}                       Văn Phòng Phẩm > Bút Các Loại > Bút Chì
${ten_hinh_anh}                               dang_ban_san_pham_mot_nghanh_hang_shopee.jpg
*** Test Cases ***
[Shopee] Đồng bộ trợ giá shopee hoàn lại khi trả hàng
    [Tags]   KOL-case1    shopee     new       system     dev    important
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn Giao dịch
    Bật thu khác khi bán hàng
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}     ${list_ten_sp_KV_1}
    Đi đến 'Quản lý thu khác'
    Click Cập nhật phiếu thu khác
    Click bật tự động đưa vào hoá đơn
    Click bật hoàn lại khi trả hàng
    Lưu cập nhật thu khác
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_1}    ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}     ${tro_gia_shopee_1}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh_kv}
    Tìm kiếm đơn hàng theo mã phiếu đặt                             ${ma_dh_kv}
    Kiểm tra thông tin trợ giá đơn hàng                             ${tro_gia_shopee_1}
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}   ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Đi đến trang 'hoá đơn'
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}        Chờ xử lý
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    SHIPPED      LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}        Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    TO_CONFIRM_RECEIVE     LOGISTICS_READY
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}        Đang giao hàng
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}   ${ma_dh}    CANCELLED    LOGISTICS_DELIVERY_FAILED
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}        Đang chuyển hoàn
    Kiểm tra thông tin hoá đơn trên Kiotviet                        ${list_ma_hang_KV_1}    ${list_ten_sp_KV_1}     2    ${list_gia_san_pham_1}
                                                                    ...         0           ${list_gia_san_pham_1}       ${tong_tien_don_1}
    Kiểm tra thông tin trợ giá hoá đơn                              ${tro_gia_shopee_1}
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn              ${ma_hd_kv}    ${ma_dh_kv}

[Shopee] Tạo đơn hàng không có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    Given kiểm tra trường phí trả DTGH của đơn hàng shopee
            ...    1: When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
            ...    "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000 => Chuyển trạng thái       READY_TO_SHIP
            ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = -2000, phí cố định = 2000,
            ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 4000
    [Tags]    KOL-case2    shopee     new       system     dev    important
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}                          ${account}                      ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}              ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}                      ${list_sku_san_pham_1}          ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}
    Tạo các loại phí trả đối tác giao hàng                          ${ma_dh}    2000        2000           2000
                                                                    ...         2000        2000
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Đi đến trang 'hoá đơn'
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}    Chờ xử lý
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: -2000     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         4000
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn              ${ma_hd_kv}    ${ma_dh_kv}

[Shopee] Tạo đơn hàng có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,
    ...    "seller_transaction_fee":2000,"buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...    => Chuyển trạng thái       READY_TO_SHIP => SHIPPED => Update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000
    ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...    phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    KOL-case3    shopee     new       system     dev
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}     ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_1}    ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}
    Tạo các loại phí trả đối tác giao hàng                          ${ma_dh}    -2000        2000           2000
                                                                    ...         2000        2000            0
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP   LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}             Chờ xử lý
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: 2000     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         8000
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}          ${ma_dh}   SHIPPED   LOGISTICS_DELIVERY_DONE
    Update các loại phí trả đối tác giao hàng                          ${ma_dh}    -2000        2000           2000
                                                                    ...         2000        2000           2000
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}     Giao thành công
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: 0     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         6000
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn              ${ma_hd_kv}    ${ma_dh_kv}

[Shopee] Kiểm tra trường phí trả ĐTGH khi đồng bộ hoá đơn qua danh sách lỗi
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
    ...     "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...     với hàng hóa lô date trên sàn => Chuyển trạng thái       READY_TO_SHIP => Đơn hàng vào DS hóa đơn lỗi =>
    ...     Chuyển trạng thái SHIPPED => update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000 => Đồng bộ lại hóa đơn lỗi

    ...     Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    KOL-case4    shopee     new       system     dev
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Click tắt chức năng tự động chọn hàng lô date khi tạo hoá đơn
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_2}     ${list_ten_sp_KV_2}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_2}    ${list_so_luong_san_pham_2}
                                                                    ...    ${list_gia_san_pham_2}
    Tạo các loại phí trả đối tác giao hàng                          ${ma_dh}    -2000        2000           2000
                                                                    ...         2000        2000            0
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP  LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                         ${ma_hd_kv}
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo             2
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm hoá đơn lỗi theo mã hoá đơn                                 ${ma_hd_kv}
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: 2000     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         8000
    Thay đổi trạng thái hóa đơn                                     ${shopee_shop}          ${ma_dh}   SHIPPED   LOGISTICS_DELIVERY_DONE
    Update các loại phí trả đối tác giao hàng                          ${ma_dh}    -2000        2000           2000
                                                                    ...         2000        2000           2000

    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}     Giao thành công
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: 0     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         6000
    [Teardown]    Teardown cho Tạo đơn hàng và Hoá đơn              ${ma_hd_kv}    ${ma_dh_kv}

[Shopee] Đăng bán sản phẩm lên sàn 1 nghành hàng
    [Documentation]
    [Tags]    KOL-case5    shopee     new       system     dev    important
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    chọn danh sách hàng liên kết theo tên shop                      ${shopee_shop}
    Xoá liên kết hàng hóa KV và sàn                                     ${ten_sp_KV_3}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                  ${ten_sp_KV_3}
    Click liên kết kênh bán
    Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo       Shopee
    Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo     ${shopee_shop}
    Click button tạo sản phẩm lên sàn
    Chọn ghành hàng sản phẩm trên sàn                               ${nghanh_hang_san_pham}
    Xác nhận nghành hàng
    Sửa lại tên sản phẩm đăng lên sàn                               ${ten_sp_KV_3}_ABC
    Tạo directory path cho ảnh                                      ${ten_hinh_anh}
    upload ảnh sản phẩm                                             ${image_dir_path}
    Thêm mô tả hàng hoá trên sàn                                    ${nghanh_hang_san_pham} ${nghanh_hang_san_pham} ${nghanh_hang_san_pham}
    Chọn Brand cho hàng hoá                                         Thiên Long
    Nhập cân nặng sản phẩm                                          500
    Nhập chiều dài sản phẩm                                         20
    Nhập chiều rộng sản phẩm                                        10
    Nhập chiều cao sản phẩm                                         15
    Lưu và đăng bán sản phẩm
    Đóng popup liên kết hàng kv lên tiki, lazada, shopee, sendo
    Kiểm tra message đăng bán hàng lên sàn thành công               Thêm mới sản phẩm lên Shopee thành công. Vui lòng chờ ít phút để Shopee phê duyệt và tự động liên kết đồng bộ.
    Đi đến 'Thiết lập cửa hàng'
    Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết    ${ten_sp_KV_3}    ${ten_sp_KV_3}_ABC
    [Teardown]    run keywords    Log skip test condition    AND    Xoá sản phẩm trên sàn Shopee    ${ma_hang_sp_KV_3}
*** Keywords ***
Tạo directory path cho ảnh
    [Arguments]    ${ten_hinh_anh}
    ${image_dir_path}  normalize path    ${CURDIR}../../../../../../Resources/Environment_Data/Image_Data/${ten_hinh_anh}
    set test variable     ${image_dir_path}     ${image_dir_path}

Xoá sản phẩm trên sàn Shopee
    [Arguments]    ${sku_sp_tren_san}
    run keyword and ignore error    Xoá sản phẩm trên sàn shopee Platform SANDBOX    ${shopee_shop}    ${sku_sp_tren_san}

Kiểm tra kết quả liên kết hàng hoá trên Danh sách hàng liên kết
    [Arguments]    ${ten_san_pham_tren_san}    ${ten_san_pham_KV}
    ${retry_interval}    set variable    30s
    FOR   ${i}   IN RANGE    ${retry}
        ${results}    Tìm kiếm hàng hoá trên sàn TMDT    Shopee    ${shopee_shop}    ${ten_san_pham_tren_san}
        ${check}   run keyword and return status    should contains    ${results}     ${ten_san_pham_KV}
        Đóng menu danh sách hàng liên kết
        exit for loop if    '${check}'=='True'
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    Hàng hoá trên sàn chưa liên kết với hàng hoá KiotViet

Xoá liên kết hàng hóa KV và sàn
    [Documentation]    Xoá liên kết hàng hóa KV và sàn NẾU CÓ, KHÔNG CÓ SẼ KHÔNG FAIL
    [Arguments]    ${ten_sp_tren_san}
    Chọn filter 'Đã liên kết'
    wait until page finish loading
    ${res}    Tìm kiếm hàng hóa trên sàn    ${ten_sp_tren_san}
    run keyword if    ${res}    Xóa tất cả liên kết hàng hóa kiotviet đã liên kết
    Đóng menu danh sách hàng liên kết

Tìm hoá đơn lỗi trên popup Sync hoá đơn
    [Arguments]    ${invoice_code}
    Mở popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    FOR    ${i}    IN RANGE    ${retry}
        ${check}    run keyword and return status    Tìm hoá đơn lỗi theo mã hoá đơn    ${invoice_code}
        exit for loop if    ${check}
        sleep    ${retry_interval}
    END
    run keyword if    '${check}'=='False'    Fail    KHông tìm thấy hoá đơn lỗi trên popup sync hoá đơn

Chờ đến khi hóa đơn thay đổi trạng thái
    [Arguments]    ${ma_hd_kv}     ${trang_thai}
    FOR     ${i}    IN RANGE    ${retry}
        run keyword and ignore error    Tìm kiếm hóa đơn theo mã hóa đơn    ${ma_hd_kv}
        ${status}    ${result}  run keyword and ignore error    Kiểm tra trạng thái giao trên hóa đơn     ${trang_thai}
        exit for loop if    '${status}'=='PASS'
        sleep   ${retry_interval}
    END
    run keyword if    '${status}'=='FAIL'    fail    Hóa đơn không thay đổi trạng thái

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}

Teardown cho Tạo đơn hàng và Hoá đơn
    [Arguments]    ${ma_hd_kv}    ${ma_dh_kv}
    Log skip test condition
    Delete invoice by invoice code    ${ma_hd_kv}
    Delete order frm Order code    ${ma_dh_kv}
    Delete customer by phone number thr API    ${dien_thoai}
    close all browsers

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
    ${tong_cong}        evaluate    ${tong_tien_hang}-${giam_gia}+${tro_gia_shopee_1}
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
    [Arguments]    ${input_shop_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}     ${tro_gia_shopee}=0    ${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}    ${list_sku_san_pham}    ${list_so_luong_san_pham}    ${list_gia_san_pham}    ${giam_gia}    ${tro_gia_shopee}
    ${get_ma_dh_shopee}     get from dictionary    ${info}     ma_dh_shopee
    ${item_id}              get from dictionary    ${info}     item_id
    ${ten_kh}               get from dictionary    ${info}     ten_kh
    ${dien_thoai}           get from dictionary    ${info}     dien_thoai
    ${dia_chi}              get from dictionary    ${info}     dia_chi
    ${phuong_xa}            get from dictionary    ${info}     phuong_xa
    set test variable       ${ma_dh_kv}         DHSPE_${get_ma_dh_shopee}
    set test variable       ${ma_kh}            KHSPE${get_ma_dh_shopee} - ${ten_kh}
    set test variable       ${ma_hd_kv}         HDSPE_${get_ma_dh_shopee}
    set test variable       ${ma_dh}            ${get_ma_dh_shopee}
    set test variable       ${get_item_id}      ${item_id}
    set test variable       ${ten_kh}           ${ten_kh}
    set test variable       ${dien_thoai}       ${dien_thoai}
    set test variable       ${dia_chi}          ${dia_chi}
    set test variable       ${phuong_xa}        ${phuong_xa}
    log to console          Check mã đơn hàng ${ma_dh_kv}