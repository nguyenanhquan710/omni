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
[Tiki] Xác nhận còn hàng hàng loạt đơn dropship Tiki
    [Documentation]     Tạo 2 Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn còn hàng
    ...                 EXPECT: Xác nhận còn hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã xử lý"
    [Tags]              KOL-6976  dev    pos-api   tiki   system
    Tạo đơn hàng tiki và lấy danh sách mã đơn hàng                  ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Xác nhận danh sách đơn hàng dropship tiki trên posonline        ${list_order_sn}      ${tiki_api_shop_id}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý          ${list_order_sn[0]}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý          ${list_order_sn[1]}

[Tiki] Xác nhận còn hàng hàng loạt đơn seller_delivery Tiki
    [Documentation]     Tạo 2 Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    ...                 BUG: k về tab đã hủy
    [Tags]              KOL-7003   dev   pos-api   tiki   system
    Tạo đơn hàng tiki và lấy danh sách mã đơn hàng                                   ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     seller_delivery      queueing
    Xác nhận danh sách đơn hàng seller delivery tiki chưa xử lý trên posonline       ${list_order_sn}      ${tiki_api_shop_id}   confirm=false
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý                                  ${list_order_sn[0]}
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý                                  ${list_order_sn[1]}

[Tiki] Xác nhận hết hàng hàng loạt đơn dropship Tiki
    [Documentation]     Tạo 2 Đơn hàng dropship trên sàn TIKI có trạng thái "Statuses = queueing ". Check chọn 2 đơn hàng click "nhận đơn" hàng loạt, chọn hết hàng
    ...                 EXPECT: Xác nhận hết hàng thành công các đơn hàng chuyển từ tab "chưa xử lý" sang tab "đã hủy"
    [Tags]              KOL-7006   dev   pos-api   tiki   system
    Tạo đơn hàng tiki và lấy danh sách mã đơn hàng                  ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}     dropship      queueing
    Xác nhận danh sách đơn hàng dropship tiki trên posonline        ${list_order_sn}      ${tiki_api_shop_id}
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý                 ${list_order_sn[0]}
    Kiểm tra đơn hàng không nằm trong DS Chưa xử lý                 ${list_order_sn[1]}

[Tiki] Tạo đơn hàng Tiki trạng thái picking đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = picking "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7014    dev   pos-api   smoke   system   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}     ${so_luong_sp_tiki}      dropship       picking
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra trạng thái đơn hàng                                picking
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}

[Tiki] Tạo đơn hàng Tiki trạng thái packaging đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = packaging "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7015   pos-api   smoke   system   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra trạng thái đơn hàng                                packaging
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}

[Tiki] Tạo đơn hàng Tiki trạng thái finished_packing đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = finished_packing "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn chưa sẵn sàng giao
    [Tags]             KOL-7016   pos-api   smoke   system   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       finished_packing
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra trạng thái đơn hàng                                finished_packing
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}

[Tiki] Tạo đơn hàng Tiki trạng thái ready_to_ship đồng bộ về tab đã xử lý
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = ready_to_ship "
    ...                EXPECT: Đơn hàng  đồng bộ về trong DS " đã xử lý " và trạng thái đơn đã sẵn sàng giao
    [Tags]             KOL-7073   dev   pos-api   smoke   system  tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       ready_to_ship
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra trạng thái đơn hàng                                ready_to_ship
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý        ${order_sn}

[Tiki] Sẵn sàng giao đơn hàng Tiki
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = packaging " .Thao tác sẵn sàng giao đơn hàng
    ...                EXPECT: Đơn hàng chuyển sang trạng thái đã sẵn sàng giao
    [Tags]             KOL-7089   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}
    Chuyển sang trạng thái đã sẵn sàng giao cho đơn hàng tiki   ${order_sn}
    Kiểm tra đơn hàng đã sẵn sàng giao trong DS Đã xử lý        ${order_sn}