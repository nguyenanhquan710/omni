*** Settings ***
Resource           ../../../../Api/import.robot
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/Pos_Online/api_tiki.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           tao_don_dat_hang_kw.robot
Library            DateTime

*** Variables ***
${ten_sp_tren_san_tiki}             Ngăn kéo đựng tiền KPOS CK-410 (Nhập khẩu)
${SKU_sp_tren_san_tiki}             CK-410
${ten_sp_kv}                        sp tiki pos
${ma_sp_kv}                         SP9555561150

@{so_luong_sp_tiki}                 1
@{gia_san_pham}                     66000
@{list_ten_sp_tren_san_tiki}        Ngăn kéo đựng tiền KPOS CK-410 (Nhập khẩu)
@{List_SKU_sp_tren_san_tiki}        CK-410
@{list_so_luong_sp_tiki}            1
@{list_gia_san_pham}                66000

@{ten_sp_lo_date_san}               Máy quét mã vạch KPOS XL – 5500A(Nhập khẩu)
@{SKU_sp_lo_date_san}               KPOS-XL-5500A
@{sp_lo_date_kv}                    sp lô date tiki - M
@{ma_sp_lo_date_kv}                 SP9555561151
@{sp_imei_kv}                       sp imei tiki
@{ma_sp_emei_kv}                    SP9555561152
@{ten_sp_emei_san}                  Gấu Teddy nhồi bông mini dễ thương kích thước 12cm - #1
@{SKU_sp_emei_san}                  111111

#Phương thức vận chuyển
${SUITE_DOCUMENTATION}              seller_delivery = Nhà bán vận hành
...                                 dropship = Giao từ nhà bán
...                                 tiki_delivery = Tiki giao hàng
...                                 cross_border = Giao từ nước ngoài
...                                 instant_delivery = Dịch vụ

*** Keywords ***
Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa
    [Arguments]     ${sku_sp_kv}
    ${res}      Lấy danh sách đã liên kết hàng hóa Tiki
    should contain       ${res.text}     ${sku_sp_kv}

Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa
    [Arguments]     ${sku_sp_kv}
    ${res}      Lấy danh sách chưa liên kết hàng hóa Tiki
    should not contain       ${res.text}     ${sku_sp_kv}

Kiểm tra chưa có liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${resp}    API GET thông tin hàng hóa trên sàn Tiki            ${tiki_shop}        ${sku_sp_san}
    log    ${resp}
    ${check}    run keyword and return status      should contain            ${resp.text}        "KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping HH Tiki bằng sản phẩm trên sàn     ${tiki_shop}    ${sku_sp_san}

Thay đổi tồn của sản phẩm Pos Online
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

Tính số lượng hàng cần nhập theo số lượng khách đã đặt hàng
    [Arguments]    ${ma_hh}
    ${resp}    Get product kv Info thr API      ${ma_hh}
    ${khach_dat}    get value from json    ${resp.json()}       $..Data[1].Reserved
    ${khach_dat}    set variable     ${khach_dat}[0]
    ${so_luong}  evaluate    ${khach_dat}+10
    set test variable    ${so_luong_can_nhap}     ${so_luong}

Nhập hàng cho sản phẩm KV
    [Arguments]     ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_1}    lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${resp}    Tạo phiếu nhập hàng cho hàng hóa thường        ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_2}     lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${check}    evaluate    ${ton_kv_2}-${ton_kv_1}
    should be equal as numbers     ${check}     ${so_luong_nhap}
    set test variable      ${ma_phieu_nhap}     ${resp.json()['CompareCode']}

Kiểm tra Lịch sử đồng bộ
    [Arguments]     @{noi_dung}
    run keyword and warn on failure     Kiểm tra nội dung đồng bộ trên lịch sử thao tác    @{noi_dung}

Kiểm tra nội dung đồng bộ trên lịch sử thao tác
    [Arguments]    @{noi_dung}
    FOR     ${i}    IN RANGE     ${retry}
        ${check}    run keyword and return status     Kiểm tra nội dung lịch sử thao tác     @{noi_dung}
        exit for loop if     ${check}
        run keyword if      '${check}'=='False'    sleep     ${retry_interval}
        run keyword if      '${i}'=='3'    FAIL      Chưa có LSTT đồng bộ tồn
    END