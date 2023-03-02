*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot
Resource           ../../../../Api/api_lich_su_thao_tac.robot

*** Variables ***
${ten_san_pham_tren_san}                      Balo mini dành cho bé 5 tuổi - KOL Auto - Default
${ma_SKU_san_pham_tren_san}                   SP9555557633
${ma_SKU_san_pham_tren_san_02}                14301POSnoStockSKU
${ma_sp_kv}                                   SP9555557756
${ten_san_pham_tren_kv}                       auto_tittok_pos
${gia_sp_kv}                                  1000
@{list_sku_san_pham}                          SP9555557633
@{list_sku_san_pham_02}                       14301POSnoStockSKU
#case liên kết 1-n
${ten_san_pham_tren_san_1}                    Dao rọc giấy tiện lợi văn phòng - Default
${ma_SKU_san_pham_tren_san_1}                 S232243360167
${sp_lo_date_kv}                              sp lô date tiktok
${ma_sp_lo_date_kv}                           SP9555561144
@{sp_lo_date_san}                             S237744212438
${sp_imei_kv}                                 sp imei tiktok
${ma_sp_emei_kv}                              SP9555561146
@{sp_emei_san}                                S231805871500

*** Keywords ***
Check liên kết 1 - N giữa SP sàn và KV
    [Arguments]     ${sku_sp_kv}    @{list_check}
    ${retry_1}    evaluate     ${retry}-1
    FOR    ${i}    IN    @{list_check}
        FOR     ${j}    IN RANGE      ${retry}
            ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}       ${i}
            ${check}    RUN KEYWORD AND RETURN STATUS     should contain              ${resp.text}         KvProductSku":"${sku_sp_kv}"
            exit for loop if     ${check}
            run keyword if     '${j}'=='${retry_1}'    FAIL     Chưa liên kết hh ${i}
            sleep     ${retry_interval}
        END
    END

Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_3}    evaluate    ${tong_ton}//3
    ${ton_2}    evaluate    (${tong_ton}-${ton_3})//2
    ${ton_1}    evaluate     ${tong_ton}-(${ton_3}+${ton_2})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}    ${ton_3}
    set test variable    @{sl_ton}    @{sl_ton}

Tạo biến hàng hóa cho sp trùng sku và sp KV
    [Arguments]     ${sku_hh_san}    ${ma_hh_KV}    ${ten_hh_KV}
    set test variable     ${sku_hh_san}    ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${ten_hh_san}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemName
    ${length}    get length     ${ten_hh_san}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${ten_hh_san_${i}}     ${ten_hh_san}[${i}]
    END
    set test variable     ${ma_hh_KV}    ${ma_hh_KV}
    set test variable     ${ten_hh_KV}    ${ten_hh_KV}

Kiểm tra hàng hóa đã mapping
    [Arguments]     ${ma_sku_san}    ${ma_sp_kv}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}        ${ma_sku_san}
    should contain     ${resp.text}     "KvProductSku":"${ma_sp_kv}"

Kiểm tra hàng hóa đã tự động mapping qua API
    [Arguments]    ${ma_sku_san}    ${ma_sp_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã mapping    ${ma_sku_san}    ${ma_sp_kv}

Kiểm tra hiển thị đúng các setting đã thiết lập ở bên Pos
    [Arguments]    ${san_tmdt}    @{check_msg}
    ${resp}    Lấy thông tin cấu hình thiết lập tính năng tiktok posonline
    should contains    ${resp.text}

Mapping hàng hóa trên Pos online
    [Arguments]    ${tiktok_shop}      ${ma_SKU_san_pham_tren_san}      ${ma_hang_tren_kv}
    run keyword and ignore error          Xóa mapping hàng hóa trên sàn tiktok Pos    ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok Pos   ${tiktok_shop}     ${ma_SKU_san_pham_tren_san}     ${ma_hang_tren_kv}

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok           ${tiktok_shop}        ${sku_sp_san}
    should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Documentation]     ${input_product}= mã sku sp trên sàn
    [Arguments]     ${input_tiktok}      ${gia}               ${input_product}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..skus[?(@.seller_sku=="${input_product}")]..original_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Thay đổi giá sản phẩm KV
    [Arguments]     ${ma_sp_kv}     ${gia_ban}=random
    ${tinh_gia}                  generate random string      2    456789
    ${gia_ban}    set variable if     '${gia_ban}'!='random'     ${gia_ban}    ${tinh_gia}
    set test variable           ${gia_ban}     ${gia_ban}000
    Update product thr API      none  ${ma_sp_kv}  none  ${gia_ban}   none

Thay đổi tồn của sản phẩm Pos Online
    [Arguments]    ${ma_sp_kv}     ${ton}=random
    ${tinh_ton}                  generate random string      3   123456789
    ${ton_moi}    set variable if     '${ton}'!='random'     ${ton}    ${tinh_ton}
    set test variable           ${ton_moi}     ${ton_moi}
    Update product thr API      none  ${ma_sp_kv}  none  none   ${ton_moi}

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

Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa
    [Arguments]     ${ma_hh_kv}    @{check_msg}
    ${resp}    Lấy thông tin liên kết kênh bán tại danh mục hàng hóa     ${ma_hh_kv}
    should contains     ${resp.text}    @{check_msg}

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_2}    evaluate    ${tong_ton}//2
    ${ton_1}    evaluate     ${tong_ton}-${ton_2}
    ${sl_ton}    create list    ${ton_1}    ${ton_2}
    set test variable    ${sl_ton}    ${sl_ton}

Lấy tồn kho HH KV
    [Arguments]     ${ma_hh_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_hh_kv}
    set test variable     ${ton_kho}    ${ton_kho}

Lấy Item ID của sản phẩm
    [Arguments]     ${sku_hh_san}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}
    ${item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemId
    ${par_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ParentItemId
    ${length}    get length     ${item_id}
    FOR    ${i}    IN RANGE        ${length}
        set test variable     ${item_id_${i}}     ${item_id}[${i}]
        set test variable     ${parent_item_id_${i}}     ${par_item_id}[${i}]
    END

Lấy item id và parent item id của list hh sàn
    [Arguments]    @{sku_hh_san}
    ${length}    get length     ${sku_hh_san}
    ${list_item_id}     create list
    ${list_parent_item_id}      create list
    FOR    ${i}    IN RANGE    ${length}
        ${resp}    API GET thông tin hàng hóa trên sàn tiktok       ${tiktok_shop}    ${sku_hh_san}[${i}]
        ${i}    convert to string    ${i}
        ${item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}[${i}]')].ItemId
        set test variable    ${item_id_${i}}        ${item_id}[0]
        log    ${item_id_${i}}
        ${parent_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}[${i}]')].ParentItemId
        set test variable    ${parent_item_id_${i}}     ${parent_item_id}[0]
        log    ${parent_item_id_${i}}
    END

Kiểm tra đồng bộ tồn kho sau khi mapping 1-n
    [Arguments]     ${input_tiktok}     ${sl_ton}     @{Sku_sp_san}
    ${lenght}       get length    ${Sku_sp_san}
    @{list_ton_tiktok}       create list
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${i}    IN RANGE    ${lenght}
        ${response}      Get item information via tiktok api   ${input_tiktok}     ${Sku_sp_san}[${i}]
        ${ton_tiktok}    Get Value From Json    ${response.json()}     $.data.skus[?(@.seller_sku=='${sku_sp_san}[${i}]')]..available_stock
        set test variable        ${ton_tiktok_${i}}    ${ton_tiktok}[0]
        append to list    ${list_ton_tiktok}     ${ton_tiktok_${i}}
        log     ${ton_tiktok_${i}}
        ${check}    run keyword and return status   list should contain value    ${sl_ton}     ${ton_tiktok_${i}}
        run keyword if    '${check}'=='False'    sleep       ${retry_interval}
        run keyword if     '${i}'=='${fail_retry}'    fail    chưa đồng bộ tồn "${sl_ton} not contain  ${ton_tiktok}
    END

Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}
    ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${sku_sp_san}
    ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
    run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_sp_san}

Kiểm tra hàng hóa nằm trong danh sách đã liên kết hàng hóa
    [Arguments]     ${sku_sp_kv}
    ${res}      Lấy danh sách đã liên kết hàng hóa Tiktok
    should contain       ${res.text}     ${sku_sp_kv}

Kiểm tra hàng hóa không nằm trong danh sách chưa liên kết hàng hóa
    [Arguments]     ${sku_sp_kv}
    ${res}      Lấy danh sách chưa liên kết hàng hóa Tiktok
    should not contain       ${res.text}     ${sku_sp_kv}

Nhập hàng cho sản phẩm KV
    [Arguments]     ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_1}    lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${resp}    Tạo phiếu nhập hàng cho hàng hóa thường        ${ma_hh_kv}    ${ten_nha_cc}    ${so_luong_nhap}
    ${ton_kv_2}     lấy thông tin tồn kho hh kv qua api     ${ma_hh_kv}
    ${check}    evaluate    ${ton_kv_2}-${ton_kv_1}
    should be equal as numbers     ${check}     ${so_luong_nhap}
    set test variable      ${ma_phieu_nhap}     ${resp.json()['CompareCode']}

Xóa hàng hóa đã liên kết trên kv
    ${response}     Lấy thông tin hàng hóa trên danh sách đã liên kết          200     ${channel_id}
    ${kvProductId}    get value from json      ${response.json()}    $..KvProductId
    log    ${kvProductId}
    FOR    ${id}    IN     @{kvProductId}
        run keyword and ignore error    Delete product by product id thr API      ${id}
    END

Xóa hàng hóa tiktok hàng loạt
    ${response}     Lấy thông tin hàng hóa trên danh sách đã liên kết          600     ${channel_id}
    ${parentItemId}    get value from json      ${response.json()}    $..ParentItemId
    ${id1}  set variable    none
    FOR    ${id}    IN     @{parentItemId}
        run keyword if    '${id1}'!='${id}'     run keyword and ignore error    Xóa hàng hóa tiktok      ${tiktok_shop}    ${id}
        ${id1}  set variable    ${id}
    END