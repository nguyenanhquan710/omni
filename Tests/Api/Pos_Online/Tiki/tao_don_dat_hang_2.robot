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
[Tiki] In phiếu danh sách sản phẩm đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in danh sách sản phẩm
    ...                EXPECT: in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7137   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}
    In phiếu giao cho đơn hàng tiki                             ${order_sn}     TikiOrder   shipping_label_url
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                 ${order_sn}

[Tiki] In nhãn vận chuyển đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in nhãn vận chuyển
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7138   dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}
    In phiếu giao cho đơn hàng tiki                             ${order_sn}     TikiOrder   shipping_stamp_url
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                 ${order_sn}

[Tiki] In phiếu danh sách sản phẩm và nhãn vận chuyển đơn dropship
    [Documentation]    Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao hàng, chọn in phiếu danh sách sản phẩm và nhãn vận chuyển
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7139    dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}
    In phiếu giao cho đơn hàng tiki                             ${order_sn}     TikiOrder
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                 ${order_sn}

[Tiki] In phiếu giao hàng đơn seller_delivery
    [Documentation]    Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = "packaging" .Thao tác in phiếu giao
    ...                EXPECT:   in thành công đơn hàng chuyển sang trạng thái đã in phiếu giao
    [Tags]             KOL-7140    dev   pos-api   tiki    system
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery       packaging
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng chưa sẵn sàng giao trong DS Đã xử lý      ${order_sn}
    In phiếu giao cho đơn hàng tiki                             ${order_sn}     TikiOrder
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đã in phiếu giao                 ${order_sn}

[Tiki] Tạo đơn hàng trạng thái delivered đồng bộ về tab đã giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = delivered  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đã giao
    [Tags]            KOL-7143    dev    pos-api    smoke   tiki
    Tạo đơn hàng tiki trên posonline                        ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery       delivered
    Lấy thông tin đơn hàng pos online tiki                  ${order_sn}
    Kiểm tra trạng thái đơn hàng                            delivered
    Kiểm tra đơn hàng trong DS Đã giao                      ${order_sn}

[Tiki] Tạo đơn hàng trạng thái complete đồng bộ về tab đã giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = complete  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đã giao
    [Tags]            KOL-7144    dev    pos-api    smoke   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship     complete
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đã giao                          ${order_sn}

[Tiki] Tạo đơn hàng trạng thái shipping đồng bộ về tab đang giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình seller_delivery trên sàn TIKI có trạng thái "Statuses = shipping  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đang giao "
    [Tags]            KOL-7145    dev    pos-api    smoke   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      seller_delivery     shipping
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đang giao                        ${order_sn}

[Tiki] Tạo đơn hàng trạng thái handover_to_partner đồng bộ về tab đang giao Tiki
    [Documentation]   Tạo Đơn hàng mô hình dropship trên sàn TIKI có trạng thái "Statuses = handover_to_partner  "
    ...               EXPECT: Đơn hàng  đồng bộ về trong DS " Đang giao "
    [Tags]            KOL-7146    dev    pos-api    smoke   tiki
    Tạo đơn hàng tiki trên posonline                            ${tiki_shop}     ${SKU_sp_tren_san_tiki}    ${ten_sp_tren_san_tiki}    ${gia_san_pham}    ${so_luong_sp_tiki}      dropship     handover_to_partner
    Lấy thông tin đơn hàng pos online tiki                      ${order_sn}
    Kiểm tra đơn hàng trong DS Đang giao                        ${order_sn}