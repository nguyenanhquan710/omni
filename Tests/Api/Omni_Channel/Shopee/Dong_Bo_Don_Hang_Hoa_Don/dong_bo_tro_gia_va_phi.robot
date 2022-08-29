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
@{list_sku_san_pham_2}                        bbbbb    # tên sp trên sàn Bánh kẹo A
@{list_so_luong_san_pham_2}                   2
@{list_gia_san_pham_2}                        20000
@{list_ten_sp_KV_2}                           AUTO SHOPEE FEE kiểm tra phí dtgh lodate
#Đăng bán sản phẩm 1 ghành hàng
${ten_sp_KV_3}                                Auto Đăng bán sản phẩm 1 nghành hàng
${ma_hang_sp_KV_3}                            AUTOsHOPE74s8gq
${nghanh_hang_san_pham}                       Văn Phòng Phẩm > Bút Các Loại
${ten_hinh_anh}                               dang_ban_san_pham_mot_nghanh_hang_shopee.jpg
*** Test Cases ***
[Shopee] Đồng bộ trợ giá shopee hoàn lại khi trả hàng
    [Tags]    omni       KOL-3747    shopee    system    dev   price
    Kiểm tra thu khác đã được tạo                                   THSPE_60589      Trợ giá Shopee
    Cập nhật thông tin trợ giá shopee                               THSPE_60589     5000
    Lấy thông tin cấu hình thiết lập                                shopee
    comment    Bật tự động chọn lodate khi tạo hóa đơn đối với hàng lodate    auto_sync_batch_expire=${False}
    Bật/Tắt đồng bộ đơn hàng                                        shopee       auto_sync_batch_expire=${False}
    Tạo biến hàng hóa sàn và KV                                     lodateCreateOder457                    KOL1689dhhrlwleuufshopee    KOL-1689 Tạo đơn đặt hàng lodate shopee
    Tạo list biến đầu vào cho đơn hàng                              list_sku_san_pham           ${sku_hh_san}
    Tạo list biến đầu vào cho đơn hàng                              list_so_luong_san_pham      2
    Tạo list biến đầu vào cho đơn hàng                              list_gia_san_pham           87000
    Kiểm tra hàng hóa lodate KV đã được tạo                         ${ma_hh_KV}                 ${ten_hh_KV}
    Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết                              ${sku_hh_san}    ${ma_hh_KV}
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}     ${list_sku_san_pham}     ${list_so_luong_san_pham}     ${list_gia_san_pham}
    Chờ đến khi đơn hàng tạo thành công                             ${ma_dh}
    Kiểm tra thông tin đơn hàng                                     ${ma_dh}
#    #########Kiểm tra Lịch sử đồng bộ
    Update trạng thái hóa đơn                                       ${ma_dh}           READY_TO_SHIP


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
    Kiểm tra thông tin hoá đơn trên Kiotviet                        ${list_ma_hang_KV_1}    ${list_ten_sp_KV_1}     2    ${list_gia_san_pham_1}
                                                                    ...         0           ${list_gia_san_pham_1}       ${tong_tien_don_1}
    Kiểm tra thông tin trợ giá hoá đơn                              ${tro_gia_shopee_1}
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng không có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    Given kiểm tra trường phí trả DTGH của đơn hàng shopee
            ...    1: When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
            ...    "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000 => Chuyển trạng thái       READY_TO_SHIP
            ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = -2000, phí cố định = 2000,
            ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 4000
    [Tags]    omni        KOL-3748    shopee        system     dev   price
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}                          ${account}                      ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}              ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}                      ${list_sku_san_pham_1}          ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}
    Update các loại phí trả đối tác giao hàng                          ${ma_dh}    2000        2000           2000
                                                                    ...         2000        2000
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP  LOGISTICS_READY
    Đi đến trang 'hoá đơn'
    Chờ đến khi hóa đơn thay đổi trạng thái                         ${ma_hd_kv}    Chờ xử lý
    Kiểm tra thông tin các loại phí trả đối tác giao hàng           Phí vận chuyển: -2000     Phí cố định: 2000     Phí dịch vụ: 2,000    Phí thanh toán: 2,000
    Kiểm tra tiền cần trả đối tác giao hàng                         4000
    [Teardown]    close all browsers

[Shopee] Tạo đơn hàng có phí vận chuyển buyer_paid_shipping_fee
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,
    ...    "seller_transaction_fee":2000,"buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...    => Chuyển trạng thái       READY_TO_SHIP => SHIPPED => Update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000
    ...    Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...    phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    omni        KOL-3749    shopee   system     dev   price
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Kiểm tra liên kết hàng hoá giữa sàn và KV                       ${list_sku_san_pham_1}     ${list_ten_sp_KV_1}
    Đi đến trang 'đặt hàng'
    Tạo đơn đặt hàng trên sàn shopee                                ${shopee_shop}    ${list_sku_san_pham_1}    ${list_so_luong_san_pham_1}
                                                                    ...    ${list_gia_san_pham_1}
    Update các loại phí trả đối tác giao hàng                          ${ma_dh}    -2000        2000           2000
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
    [Teardown]    Close all browsers

[Shopee] Kiểm tra trường phí trả ĐTGH khi đồng bộ hoá đơn qua danh sách lỗi
    [Documentation]    When tạo đơn hàng  có "final_shipping_fee":2000,"commission_fee":2000,"service_fee":2000,"seller_transaction_fee":2000,
    ...     "buyer_paid_shipping_fee": 0,"seller_coin_cash_back":2000
    ...     với hàng hóa lô date trên sàn => Chuyển trạng thái       READY_TO_SHIP => Đơn hàng vào DS hóa đơn lỗi =>
    ...     Chuyển trạng thái SHIPPED => update phí vận chuyển thực tế buyer_paid_shipping_fee"= 2000 => Đồng bộ lại hóa đơn lỗi

    ...     Then trường phí trả DTGH tại đặt hàng và hóa đơn view như sau : phí vận chuyển = 0 , phí cố định = 2000,
    ...     phí dịch vụ = 2000,phí thanh toán = 2000 , tổng phí : 6000
    [Tags]    omni        KOL-3750    shopee     price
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
    Update các loại phí trả đối tác giao hàng                       ${ma_dh}    -2000        2000           2000
                                                                    ...         2000        2000            0
    Chuyển trạng thái đơn hàng                                      ${shopee_shop}    ${ma_dh}    READY_TO_SHIP  LOGISTICS_REQUEST_CREATED
    Đi đến trang 'hoá đơn'
    Tìm hoá đơn lỗi trên popup Sync hoá đơn                         ${ma_hd_kv}
    Chọn lô trên popup Sync Tiki, Lazada, Shopee, Sendo             2
    Click đồng bộ hoá đơn lỗi
    Đóng popup Sync hoá đơn Tiki, Lazada, Shopee, Sendo
    Tìm kiếm hoá đơn trên trang 'Hoá đơn'                                 ${ma_hd_kv}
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
    [Tags]    omni        KOL-3751    shopee    price
    Đăng nhập quản lý trên Kiotviet                                 ${web_url}    ${account}    ${password}
    Đi đến 'Thiết lập cửa hàng'
    Chọn tích hợp kênh bán theo tên sàn TMDT                        Shopee
    Mở menu cập nhật kết nối sàn giao dịch                          ${shopee_shop}
    Tắt tính năng tự động liên kết hàng trùng mã hàng - sku
    Lưu cấu hình cập nhật kết nối sàn giao dịch
    chọn danh sách hàng liên kết theo tên shop                      ${shopee_shop}
    Xoá liên kết hàng hóa KV và sàn                                     ${ten_sp_KV_3}
    Đi đến 'Danh mục'
    Tìm kiếm hàng hoá trên trang danh mục hàng hoá                  ${ten_sp_KV_3}
    Click liên kết kênh bán
    Mở popup liên kết hàng KV lên Tiki, Lazada, Shopee, Sendo       ${shopee_shop}
    Lọc tên shop trên popup kết hàng KV lên Tiki, Lazada, Shopee, Sendo     ${shopee_shop}
    Click button tạo sản phẩm lên sàn
    Chọn ghành hàng sản phẩm trên sàn                               ${nghanh_hang_san_pham}
    Xác nhận nghành hàng
    Sửa lại tên sản phẩm đăng lên sàn                               ${ten_sp_KV_3}_ABC
    Tạo directory path cho ảnh                                      ${ten_hinh_anh}
    upload ảnh sản phẩm                                             ${image_dir_path}
    Thêm mô tả hàng hoá trên sàn                                    ${nghanh_hang_san_pham} ${nghanh_hang_san_pham} ${nghanh_hang_san_pham} ${nghanh_hang_san_pham} ${nghanh_hang_san_pham}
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
                                    ...     AND    close all browsers

jdhdj
    Cập nhật thông tin trợ giá shopee     THSPE_60589     3000
*** Keywords ***
Kiểm tra thu khác đã được tạo
    [Arguments]      ${ma_thu_khac}    ${ten_loai_thu_khac}
    ${resp1}    Lấy thông tin tên loại thu khác shopee    ${ma_thu_khac}
    ${check}    run keyword and return status     Log     ${resp1.json()['Data'][0]['Id']}
    run keyword if     '${check}'=='False'     Thêm loại thu khác     ${ma_thu_khac}     ${ten_loai_thu_khac}

Tính số lượng tồn mới
    [Arguments]     ${ma_sp_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV    ${ma_sp_kv}
    ${dat_hang}    Lấy thông tin khách hàng đặt qua API    ${ma_sp_kv}
    ${ton_moi}     evaluate     ${ton_kho}+${dat_hang}+2
    ${ton_moi}    set test variable     ${ton_moi}

Kiểm tra đơn hàng trong danh sách lỗi
    [Arguments]    ${ma_dh_kv}     @{check_msg}
    wait until keyword succeeds    ${retry}x     ${retry_interval}     Kiểm tra danh sách đơn lỗi   ${ma_dh_kv}      ${response.text}      @{check_msg}

Kiểm tra danh sách đơn lỗi
    [Arguments]    ${ma_dh_kv}     @{check_msg}
    ${response}     Lấy danh sách đơn hàng lỗi
    should contain      ${response.text}      ${ma_dh_kv}      @{check_msg}

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH shopee bằng sản phẩm trên sàn     ${shopee_shop}    ${sku_sp_san}

Hủy đơn đặt hàng trên sàn shopee
    [Arguments]      ${ma_dh}
    Update order status cancelled Shopee thr API                    ${shopee_shop}      ${ma_dh}    CANCELLED
    Call shopee webhook create order                                ${ma_dh}            CANCELLED
    Kiểm tra đơn hàng shopee ở tab đã hủy                           ${ma_dh}

Kiểm tra thông tin hóa đơn
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_hoa_don}
    ${resp}    Lấy thông tin hóa đơn    ${ma_hoa_don}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['InvoiceDetails'][0]['ProductName']}                   ${ten_hh_KV}
    ${SubTotal}    evaluate         ${list_gia_san_pham}[0]*${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['InvoiceDetails'][0]['SubTotal']}                         ${SubTotal}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['InvoiceDelivery']['ContactNumber']}               ${dien_thoai}

Kiểm tra thông tin giao hàng
    [Arguments]      ${ma_dh}     ${expect_key}    @{msg_check}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra trạng thái giao trong thông tin giao hàng    ${ma_dh}     ${expect_key}     @{msg_check}

Update trạng thái hóa đơn
    [Arguments]      ${ma_dh}    ${status}
    Update order status thr API                                     ${shopee_shop}   ${ma_dh}    ${status}
    Call shopee webhook create order                                ${ma_dh}           ${status}

Kiêm tra Status Value hóa đơn
    [Arguments]     ${ma_hoa_don}     @{msg}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${resp}    Lấy thông tin hóa đơn   ${ma_hoa_don}
         ${check}    run keyword and return status      should contains     ${resp.text}     @{msg}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL     sai Status Value
   END

Chờ đến khi hóa đơn tạo thành công
    [Arguments]     ${ma_hoa_don}
    ${retry_1}    evaluate     ${retry}-1
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Get invoice id   ${ma_hoa_don}
        exit for loop if     ${check}
        run keyword if     '${check}'=='False'    sleep     ${retry_interval}
        run keyword if     '${i}'=='${retry_1}'    FAIL    Không tạo được đơn '${ma_hoa_don}'
   END

Kiểm tra đơn hàng shopee ở tab đã hủy
    [Arguments]     ${ma_dh}
    wait until keyword succeeds     ${retry}x    ${retry_interval}    Kiểm tra đơn hàng ở tab đã hủy    ${ma_dh}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra thông tin đơn hàng
    [Documentation]     Keyword đi kèm tạo đơn đặt hàng, phải tạo các biến kiểm tra cho toàn TC trước khi sử dụng key
    [Arguments]     ${ma_dh}
    ${resp}    Lấy thông tin đơn đặt hàng    ${ma_dh}
    #check thông tin kh
    should be equal as strings      ${resp.json()['Customer']['Name']}                              ${ten_kh}
    should be equal as strings      ${resp.json()['Customer']['ContactNumber']}                     ${dien_thoai}
    should be equal as strings      ${resp.json()['Customer']['Address']}                           ${dia_chi}_${phuong_xa}
    # check OrderDetails
    should be equal as strings      ${resp.json()['OrderDetails'][0]['Quantity']}                      ${list_so_luong_san_pham}[0]
    should be equal as numbers      ${resp.json()['OrderDetails'][0]['Price']}                         ${list_gia_san_pham}[0]
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductCode']}                   ${ma_hh_KV}
    should be equal as strings      ${resp.json()['OrderDetails'][0]['ProductName']}                   ${ten_hh_KV}
    #check DeliveryDetail
    should be equal as strings      ${resp.json()['DeliveryDetail']['Receiver']}                    ${ten_kh}
    should be equal as strings      ${resp.json()['DeliveryDetail']['Address']}                     ${dia_chi}_${phuong_xa}
    should be equal as strings      ${resp.json()['DeliveryDetail']['ContactNumber']}               ${dien_thoai}

Tạo list biến đầu vào cho đơn hàng
    [Documentation]     Key này sẽ tạo cho ta 1 list gồm các giá trị truyền vào: ví dụ list1 = {1, 4, 8, d, f} để tạo biến cho toàn TC
    [Arguments]     ${ten_list}    @{gia_tri}
    ${list1}     create list     @{gia_tri}
    set test variable    ${${ten_list}}     ${list1}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee           ${shopee_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     run keyword and ignore error     Xóa mapping HH Shopee bằng sản phẩm trên sàn      ${shopee_shop}    ${sku_sp_san}
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn Shopee      ${sku_sp_san}    ${ma_hh_KV}

Tạo biến hàng hóa sàn và KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}    ${ten_bien_sku}=sku_hh_san    ${ten_sp_san}=ten_hh_san
    set test variable     ${${ten_bien_sku}}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Shopee     ${shopee_shop}    ${sku_hh_san}
    ${ten_hh_san}    get value from json     ${resp.json()}     $.Data..ItemName
    set test variable     ${${ten_sp_san}}     ${ten_hh_san}[0]
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Login qua API
    Get BearerToken as suite variable    admin
    ${channel_id}   ${identity_id}    Get shopee channel id and identitykey id thr API      ${shopee_shop}
    set suite variable    ${channel_id}     ${channel_id}

Mapping hàng hóa trên sàn
    [Arguments]    ${ma_sku_shopee}      ${shopee_product_sku}   ${kv_product_sku}
    Run keyword and ignore error    Delete product mapping shopee thr API            ${shopee_shop}   ${shopee_product_sku}
    Mapping product with shopee thr API              ${shopee_shop}   ${shopee_product_sku}  ${kv_product_sku}

Tạo đơn đặt hàng trên sàn shopee
    [Arguments]    ${input_shop_shopee}     ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     #${giam_gia}=0
    ${info}    create order Shopee     ${input_shop_shopee}  ${list_sku_san_pham}   ${list_so_luong_san_pham}   ${list_gia_san_pham}     # ${giam_gia}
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
    log to console     Check mã đơn hàng ${ma_dh}
    Tạo thông tin giao hàng                                         ${shopee_shop}     ${ma_dh}
    Call shopee webhook create order                                ${ma_dh}           READY_TO_SHIP

Chờ đến khi đơn hàng tạo thành công
    [Arguments]    ${ma_dh_kv}
    Wait Until Keyword Succeeds    ${retry}x    ${retry_interval}    Assert order exist succeed    ${ma_dh_kv}

Chuyển trạng thái hóa đơn
    [Arguments]    ${shopee_shop}  ${input_ma_dh}  ${input_order_status}    ${logistics_status}
    Update order status Shopee thr API              ${shopee_shop}   ${input_ma_dh}    ${input_order_status}   ${logistics_status}

Thay đổi trạng thái hóa đơn
    [Arguments]     ${shopee_shop}  ${input_ma_dh}  ${input_order_status}  ${logistics_status}
    Update logistics status Shopee thr API          ${input_ma_dh}    ${input_order_status}  ${logistics_status}