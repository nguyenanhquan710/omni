*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_tiktok.robot
Resource           ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_tiktok.robot
Resource          ../../../../Web/KiotViet/dang_nhap.robot

*** Variables ***
${button_setting}             //a[@href='#/setting']
${button_setting_channel}     //div[.='Dancer']/parent::td/following-sibling::td//span[@title="Thiết lập tính năng"]
${button_on_auto mapping}     (//span[@class='toggle'])[4]
${popup_warning}              //h3[text()='Lưu ý khi tự động liên kết hàng hóa']
${button_xacnhan}             //button[text()='Xác nhận ']
${button_Save}                //a[@class='btn btn-lg btn-primary btn-icon-left']
*** Keywords ***
Kiểm tra hàng hóa trước khi bật thiết lập tự động mapping
    [Arguments]    ${hh_trung_sku}
    ${channel_id}    get tiktok channel id thr api   Dancer
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${x1}     get value from json   ${tt_hh.json()}     $.Data[?(@.ItemSku=='${hh_trung_sku}')]
    log     ${x1}
    ${x1}    convert to string     ${x1}
    should contain    ${x1}     'KvProductSku': '${hh_trung_sku}'
    should contain    ${x1}     'KvProductSku': ''

Kiểm tra hàng hóa sau khi bật thiết lập tự động mapping
    [Arguments]    ${hh_trung_sku}
    ${channel_id}    get tiktok channel id thr api   Dancer
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${x1}     get value from json   ${tt_hh.json()}     $.Data[?(@.ItemSku=='${hh_trung_sku}')]
    log     ${x1}
    ${x1}    convert to string     ${x1}
    should contain    ${x1}     'KvProductSku': '${hh_trung_sku}'
    should contain    ${x1}     'KvProductSku': '${hh_trung_sku}'

Xóa tất cả hàng hóa đã sao chép trên 1 shop
    [Arguments]    ${ten_shop}
    ${channel_id}    get tiktok channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            tiktok      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          tiktok    False
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${list_item_id}     get value from json   ${tt_hh.json()}     $.Data..ItemId
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
        run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
        ${tt_hh}    api get thông tin hàng hóa trên sàn tiktok     ${ten_shop}    ${list_item_id[${i}]}
        ${check}    run keyword and return status    Should contain    ${tt_hh.text}     KvProductSku":""
        run keyword if    '${check}'=='False'     Kiểm tra và hủy liên kết hh đối với sp trên sàn     ${ten_shop}    ${list_item_id[${i}]}
    END

Kiểm tra hàng hóa đã sao chép đúng
     [Arguments]  ${ten_shop}
    ${channel_id}    get tiktok channel id thr api   ${ten_shop}
    ${tt_hh}   Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${List_ten_sp_tiktok}     get value from json    ${tt_hh.json()}     $.Data..ItemName
    ${List_id_hh_kv}     get value from json    ${tt_hh.json()}     $.Data..KvProductId
    ${List_ten_hh_kv}     get value from json    ${tt_hh.json()}     $.Data..KvProductFullName
    ${List_code_hh_kv}     get value from json    ${tt_hh.json()}     $.Data..KvProductSku
    ${length}    get length     ${List_id_hh_kv}
    ${List_item_sku}     get value from json    ${tt_hh.json()}     $.Data..ItemSku
     FOR    ${i}    IN RANGE     ${length}
        run keyword if     '${List_id_hh_kv[${i}]}'!='0'     should be equal as strings     ${List_item_sku[${i}]}     ${List_code_hh_kv[${i}]}
    END
    ${length}    get length     ${List_ten_hh_kv}
    FOR    ${i}    IN RANGE     ${length}
        run keyword if     '${List_id_hh_kv[${i}]}'!='0'     list should contain value     ${List_ten_sp_tiktok}     ${List_ten_hh_kv[${i}]}
    END

Đi đến màn hình thiết lập channel
    wait element and click    ${button_setting_channel}

Thiết lập cửa hàng
    wait element and click           ${button_on_auto mapping}
    wait until element is visible    ${popup_warning}
    wait element and click           ${button_xacnhan}
    wait element and click           ${button_Save}

Kiểm tra mapping hàng hóa
     [Arguments]     ${ten_shop}
    ${channel_id}    get tiktok channel id thr api   ${ten_shop}
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${List_ItemId_sp_tiktok}     get value from json    ${tt_hh.json()}     $.Data..ItemId
    Log    ${List_ItemId_sp_tiktok}
    ${List_Mahh_sp_kv}     get value from json    ${tt_hh.json()}     $.Data..KvProductSku
    Log     ${List_Mahh_sp_kv}
    ${lenght}    get length     ${List_ItemId_sp_tiktok}
    FOR    ${i}    IN RANGE    ${lenght}
      should be equal as strings       ${List_ItemId_sp_tiktok[${i}]}    ${List_Mahh_sp_kv[${i}]}
    END

Tính số lượng tồn khi liên kết 1 hh KV và 2 hh sàn
    [Arguments]     ${tong_ton}
    ${ton_1}    evaluate    ${tong_ton}//2
    ${ton_2}    evaluate    (${tong_ton}-${ton_1})
    @{sl_ton}    create list     ${ton_1}    ${ton_2}
    set test variable    @{sl_ton}    @{sl_ton}

Kiểm tra đồng bộ giá trên tiktok thông qua API
    [Arguments]     ${input_tiktok}      ${gia}       ${input_product}
    wait until keyword succeeds    ${retry}x    ${retry_interval}    Kiểm tra đồng bộ giá trên tiktok   ${input_tiktok}     ${gia}     ${input_product}

Kiểm tra đồng bộ giá trên tiktok
    [Arguments]      ${input_tiktok}     ${gia}    ${input_product}
    ${response}      Get item information via tiktok api   ${input_tiktok}     ${input_product}
    ${gia_tiktok}    Get data from response json   ${response.json()}     $..origin_price
    should be equal as numbers           ${gia_tiktok}      ${gia}

Thay đổi tồn - giá của sản phẩm
    [Arguments]    ${ma_sp_kv}     ${ton_moi}=random     ${gia_moi}=random
    ${ton_moi}     run keyword if     '${ton_moi}'=='random'    generate random string     2     123456789
    ${gia_moi}     run keyword if     '${gia_moi}'=='random'     generate random string     2     23456789
    set test variable           ${ton_kho_moi}     ${ton_moi}
    @{list_ton_kho}    create list     ${ton_kho_moi}
    set test variable    @{list_ton_kho}    @{list_ton_kho}
    set test variable           ${gia_moi}     ${gia_moi}000
    Update product thr API      pro     ${ma_sp_kv}     none     ${gia_moi}   ${ton_moi}

Kiểm tra hàng hóa đã sao tại danh mục hàng hóa
    [Arguments]    ${ten_hang_hoa}    @{check_msg}
    ${resp}    Lấy thông tin hàng hóa đã sao chép tại danh mục hàng hóa     ${ten_hang_hoa}
    should contains     ${resp.text}     @{check_msg}

Xóa hàng hóa sao chép tại KV
    [Arguments]    @{list_ma_hh_kv}
    FOR    ${i}    IN     @{list_ma_hh_kv}
        run keyword and ignore error     delete product thr api     ${i}
    END

Lấy thông tin hàng hóa cùng ParentItemId
    [Documentation]     cùng có chung ParentItemId
    [Arguments]    ${ParentItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20
    ${sku_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemSku
    ${itemID_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemId
    ${itemName_list}    get value from json    ${resp1.json()}    $..Data[?(@.ParentItemId==${parent_item_id})].ItemName
    ${lenght}    get length     ${itemID_list}
    FOR    ${i}    IN RANGE    ${lenght}
        set test variable     ${sku_hh_${i}}            ${sku_list[${i}]}
        set test variable     ${ten_hh_san_${i}}        ${itemName_list[${i}]}
        set test variable     ${item_id_${i}}           ${itemID_list[${i}]}
    END

Kiểm tra hàng hóa đã sao chép
    [Arguments]     ${sku_hh_san}    @{check_msg}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh_san}
    should contains     ${resp.text}     @{check_msg}

Lấy thông tin hàng hóa trùng sku sàn Tiktok
    [Arguments]    ${sku_hh}
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    ${list_name}    Get Value From Json     ${resp.json()}      $.Data..ItemName
    ${list_id}    Get Value From Json       ${resp.json()}      $.Data..ItemId
    ${lenght}    get length     ${list_name}
    FOR    ${i}    IN RANGE    ${lenght}
        set test variable     ${ten_hh_san_${i}}        ${list_name[${i}]}
        set test variable     ${item_id_${i}}           ${list_id[${i}]}
    END

Lấy thông tin hàng hóa sàn Tiktok
    [Arguments]    ${sku_hh}    ${ten_hh_san}=ten_hh_san    ${item_id}=item_id    ${parent_id}=ParentItemId
    ${resp}    api get thông tin hàng hóa trên sàn tiktok     ${tiktok_shop}    ${sku_hh}
    set test variable     ${${parent_id}}     ${resp.json()['Data'][0]['ParentItemId']}
    set test variable     ${${ten_hh_san}}     ${resp.json()['Data'][0]['ItemName']}
    set test variable     ${${item_id}}     ${resp.json()['Data'][0]['ItemId']}

Kiểm tra và hủy liên kết hh đối với sp trên sàn
    [Arguments]    ${tiktok_shop}    @{list_sku_sp_san}
    FOR    ${i}    IN     @{list_sku_sp_san}
        ${res}    API GET thông tin hàng hóa trên sàn tiktok          ${tiktok_shop}       ${i}
        ${check}    run keyword and return status      should contain               ${res.text}         KvProductSku":""
        run keyword if    '${check}'=='False'     Xóa mapping hàng hóa trên sàn tiktok     ${tiktok_shop}    ${i}
    END

Login qua API
    Get BearerToken as suite variable    admin
    Lấy access token của sàn    tiktok
    ${channel_id}     Get tiktok channel id thr API      ${tiktok_shop}
    set suite variable    ${channel_id}     ${channel_id}