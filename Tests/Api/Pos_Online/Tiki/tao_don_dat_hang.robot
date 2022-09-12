*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           tao_don_dat_hang_kw.robot
Library            DateTime

Suite Setup        Get BearerToken as suite variable    admin

*** Variables ***
@{ten_sp_tren_san_tiki}             SP test don POS OL TIKI chua xu ly
@{SKU_sp_tren_san_tiki}             TIKI001
@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     50000
@{list_ten_sp_tren_san_tiki}        Balo cho bé     Muối sấy Ngọc Yến           Nắp cốc silicon
@{List_SKU_sp_tren_san_tiki}        TIKI001     AUTOinventoryCaseTiki      TIKI003
@{list_so_luong_sp_tiki}            1           2            3
@{list_gia_san_pham}                50000       30000        20000

#Phương thức vận chuyển
${SUITE_DOCUMENTATION}              seller_delivery = Nhà bán vận hành
...                                 dropship = Giao từ nhà bán
...                                 tiki_delivery = Tiki giao hàng
...                                 cross_border = Giao từ nước ngoài
...                                 instant_delivery = Dịch vụ

*** Test Cases ***
[Tiki] Tạo đơn hàng dropship trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Giao từ nhà bán
    [Tags]            	KOL-6812     dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}      ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     dropship

[Tiki] Tạo đơn hàng seller_delivery trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý " và phương thức vận chuyển = Nhà bán vận hành
    [Tags]            	KOL-6844     dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     seller_delivery

[Tiki] Tạo đơn hàng mô hình cross_border trên sàn tiki đồng bộ về tab Chưa xử lý
    [Documentation]     Tạo Đơn hàng mô hình cross_border trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                 EXPECT: Đơn hàng  đồng bộ về trong DS " chưa xử lý "
    [Tags]            	KOL-6847    dev    pos-api     tiki    system
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}     cross_border      queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức vận chuyển                     cross_border

[Tiki] Kiểm tra thông tin chi tiết đơn hàng
    [Documentation]    Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing "
    ...                EXPECT: Kiểm tra cột tổng đơn hàng : Hiển thị sô tiền = 100k (= grand_total truyền vào) , phương thức thanh toán = Thanh toán tiền mặt khi nhận hàng
    ...                số lương hàng hóa trong đơn = x1, ngày đặt hàng hiển thị đúng với thời gian đặt hàng trên sàn.
    [Tags]             KOL-6848    dev    pos-api    smoke    system  tiki
    Tạo đơn hàng tiki trên posonline                    ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing
    Lấy thông tin đơn hàng pos online tiki              ${order_sn}
    Kiểm tra trạng thái đơn hàng                        queueing
    Kiểm tra phương thức thanh toán                     cod
    Kiểm tra thông tin đơn hàng

[Tiki] Xác nhận còn hàng đơn dropship Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã xử lý"
    [Tags]              KOL-6875   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing
    Xác nhận đơn hàng tiki chưa xử lý trên posonline            ${order_sn}      ${tiki_api_shop_id}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}

[Tiki] Xác nhận hết hàng đơn dropship Tiki
    [Documentation]     Tạo Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    ...                 Chưa triển khai tab Đã hũy cho đơn dropship -> nên chỉ check đơn mất khỏi tab chưa xử lý
    [Tags]           	KOL-6876   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}   ${gia_san_pham}   ${so_luong_sp_tiki}   dropship   queueing
    Xác nhận đơn hàng tiki chưa xử lý trên posonline            ${order_sn}      ${tiki_api_shop_id}        confirm=false
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý             ${order_sn}
#    Kiểm tra đơn hàng trong DS Đã hủy                           ${order_sn}        #pos chưa có luồng đơn này về DS đơn hủy

[Tiki] Xác nhận còn hàng đơn seller_delivery Tiki
    [Documentation]     Tạo Đơn hàng seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đang giao"
    [Tags]              KOL-6914   dev   pos-api   tiki   system
    Tạo đơn hàng tiki trên posonline                                     ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}     seller_delivery      queueing
    Xác nhận đơn hàng seller delivery tiki chưa xử lý trên posonline     ${order_sn}      ${tiki_api_shop_id}
    Kiểm tra đơn hàng trong DS Đang giao                                 ${order_sn}

[Tiki] Xác nhận hết hàng đơn seller_delivery Tiki
    [Documentation]     Tạo Đơn hàng seller_delivery trên sàn TIKI có trạng thái "Statuses = queueing ". click "Xác nhận đơn" chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    ...                 BUG: đơn hàng về tab đang giao thay vì đã hủy
    [Tags]              KOL-6919   dev    pos-api   tiki   system
    Tạo đơn hàng tiki trên posonline                                     ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}     seller_delivery      queueing
    Xác nhận đơn hàng seller delivery tiki chưa xử lý trên posonline     ${order_sn}      ${tiki_api_shop_id}    item_enough=none
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý                      ${order_sn}
#    Kiểm tra đơn hàng trong DS Đã hủy                               ${order_sn}