*** Settings ***
Resource    ../../../../../Api/import.robot
Resource    ../../../../../Resources/Environment_Data/Env_Product/${env}.robot

*** Keywords ***
Chờ không đồng bộ thay đổi lên sàn
    Sleep    1m

Mapping hàng hóa trên sàn
    [Arguments]     ${input_tiktok}       ${ma_Sku_sp_san}      ${ma_hh_KV}
    run keyword and ignore error          Delete product mapping Tiktok thr API        ${input_tiktok}     ${ma_Sku_sp_san}    ${ma_hh_KV}
    API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok       ${input_tiktok}     ${ma_Sku_sp_san}     ${ma_hh_KV}

Xóa mapping hàng hóa trên sàn tiktok qua danh sách liên kết khi bật trùng sku
    [Arguments]     ${sku_hh_san}    ${item_id}    @{check_msg}
    ${resp}     xóa mapping hàng hóa trên sàn tiktok   ${tiktok_shop}    ${sku_hh_san}    ${item_id}    auto_mapping_pr=Yes
    should contains       ${resp.text}    @{check_msg}

Kiểm tra không có liên kết giữa hh KV và sàn
    [Arguments]    ${sku_hh_san}    ${ItemId}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok         ${tiktok_shop}        ${sku_hh_san}
    should contain              ${resp.text}         KvProductSku":""
    ${Kv_pr_id}    get value from json      ${resp.json()}    $..Data[?(@.ItemId=='${ItemId}')].KvProductId
    should be equal as strings     ${Kv_pr_id}[0]     0

Xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa khi bật trùng sku
    [Arguments]     ${ma_hh_kv}    ${item_id}    @{check_msg}
    ${check}    run keyword and return status    Xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa     ${ma_hh_kv}    ${item_id}
    should be equal as strings     ${check}    False
    ${resp}     xóa mapping hàng hóa trên sàn tiktok qua danh mục hàng hóa     ${ma_hh_kv}    ${item_id}    check_msg=yes
    should contains       ${resp.text}    @{check_msg}

Kiểm tra lỗi khi xóa mapping hàng hóa
    [Arguments]     ${input_tiktok}     ${ma_Sku_sp_san}    ${auto_mapping_pr}=no   @{check_msg}
    ${resp}     Xóa mapping hàng hóa trên sàn tiktok    ${input_tiktok}     ${ma_Sku_sp_san}    auto_mapping_pr=${auto_mapping_pr}
    should contains       ${resp.text}    @{check_msg}

Lấy tồn kho HH KV
    [Arguments]     ${ma_hh_kv}
    ${ton_kho}    Lấy thông tin tồn kho hh KV qua API    ${ma_hh_kv}
    set test variable     ${ton_kho}    ${ton_kho}

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_1}    evaluate    ${tong_ton}//2
    ${ton_2}    evaluate    (${tong_ton}-${ton_1})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Kiểm tra hủy liên kết 1-N giữa sản phẩm KV và sp sàn
    [Arguments]     ${sku_hh_san}    ${item_id}=no
    ${fail_retry}   evaluate    ${retry}-1
    FOR    ${i}    IN RANGE     ${retry}
        ${resp}    API GET thông tin hàng hóa trên sàn tiktok         ${tiktok_shop}        ${sku_hh_san}
        ${check_1}    run keyword and return status      should contain              ${resp.text}         KvProductSku":""
        ${Kv_pr_id_1}       run keyword if     '${item_id}'!='no'    get value from json      ${resp.json()}    $..Data[?(@.ItemId=='${ItemId}')].KvProductId
        ${Kv_pr_id_2}       run keyword if     '${item_id}'=='no'    get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].KvProductId
        ${Kv_pr_id}    set variable if    '${item_id}'=='no'     ${Kv_pr_id_2}    ${Kv_pr_id_1}
        ${Kv_pr_id}    set variable if      ${Kv_pr_id}     ${Kv_pr_id}[0]    still_mapping
        ${check_2}    run keyword and return status     should be equal as strings     ${Kv_pr_id}     0
        exit for loop if     '${check_1}'and'${check_2}'=='True'
        sleep      ${retry_interval}
        run keyword if     '${i}'=='${fail_retry}'    fail    chưa hủy liên kết
    END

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

Kiểm tra hh KV đã liên kết với sàn tại danh sách hàng liên kết
    [Documentation]     Cho phép check case trùng SKU và ko trùng SKU
    [Arguments]    ${sku_sp_san}    ${ma_hh_KV}
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok           ${tiktok_shop}        ${sku_sp_san}
    ${check}    run keyword and return status      should contain              ${resp.text}         KvProductSku":"${ma_hh_kv}"
    run keyword if     	'${check}' == 'False'     API Mapping hàng hóa trên sàn với sản phẩm KV sàn tiktok      ${sku_sp_san}    ${ma_hh_KV}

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

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn     tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}

Xóa liên kết mapping hàng hóa
    [Arguments]    ${ma_sp_kv}
    run keyword and ignore error         Delete product mapping Tiktok thr API         ${tiktok_shop}     ${ma_sp_kv}

Kiểm tra hàng hóa đã đồng bộ
    [Arguments]     ${ma_sp_kv}
    ${ma_sku_tiktok}    Get item sku tiktok by kv product sku     ${tiktok_shop}        ${ma_sp_kv}
    should be equal as strings    ${ma_sku_tiktok}     ${ma_sp_kv}

Kiểm tra hàng hóa đã mapping qua API
    [Arguments]    ${ma_sp_kv}
    wait until keyword succeeds    ${retry}x     ${retry_interval}    Kiểm tra hàng hóa đã đồng bộ     ${ma_sp_kv}

Tạo tồn ngẫu nhiên hh KV
    ${ton_kho}                  generate random string      3   123456789
    set test variable           ${ton_kho}     ${ton_kho}

Tạo giá bán ngẫu nhiên hh KV
    ${gia_ban}    generate random string     5     123456789
    set test variable     ${gia_ban}    ${gia_ban}

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Arguments]     ${input_tiktok}      ${gia}       ${input_product}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..original_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Tính số lượng tồn khi liên kết 1 hh KV và 3 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_3}    evaluate    ${tong_ton}//3
    ${ton_2}    evaluate    (${tong_ton}-${ton_3})//2
    ${ton_1}    evaluate     ${tong_ton}-(${ton_3}+${ton_2})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}    ${ton_3}
    set test variable    @{sl_ton}    @{sl_ton}

Tính số lượng tồn khi liên kết 1 hh KV và 4 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_4}    evaluate    ${tong_ton}//4
    ${ton_3}    evaluate    (${tong_ton}-${ton_4})//3
    ${ton_2}    evaluate    (${tong_ton}-${ton_3}-${ton_4})//2
    ${ton_1}    evaluate     ${tong_ton}-(${ton_3}+${ton_2}+${ton_4})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}    ${ton_3}    ${ton_4}
    set test variable    @{sl_ton}    @{sl_ton}

Check liên kết 1 - n tại thông tin liên kết kênh bán tại danh mục hàng hóa
    [Arguments]     ${ma_hh_kv}    @{check_msg}
    ${resp}    Lấy thông tin liên kết kênh bán tại danh mục hàng hóa     ${ma_hh_kv}
    should contains     ${resp.text}    @{check_msg}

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

Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${sku_sp_san}    # có thể thay bằng tên sp
    ${resp}    API GET thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}       ${sku_sp_san}
    @{ten_hh_san}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_hh_san}')].ItemName
    @{list_item_id}     get value from json      ${resp.json()}    $..Data[?(@.ItemSku=='${sku_sp_san}')].ItemId
    ${lenght}    get length    ${ten_hh_san}
    FOR     ${i}    IN RANGE    ${lenght}
        ${res}    API GET thông tin hàng hóa trên sàn tiktok      ${tiktok_shop}      ${ten_hh_san}[${i}]
        ${check}    run keyword and return status     should contain      ${res.text}   "KvProductId":0
        ${ma_hh_kv}    run keyword if    '${check}'!='True'    Get Value From Json      ${res.json()}    $..Data[?(@.ItemSku=='${sku_sp_san}')].KvProductSku
        run keyword if    '${check}'!='True'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${ten_hh_san}[${i}]     ${list_item_id}[${i}]
    END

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

Lấy product id của hàng hóa tiktok
    [Arguments]    ${ma_sku_tiktok}
    ${response}     Get item information via tiktok api    ${tiktok_shop}    ${ma_sku_tiktok}
    set test variable    ${product_id_tiktok}       ${response.json()['data']['product_id']}
