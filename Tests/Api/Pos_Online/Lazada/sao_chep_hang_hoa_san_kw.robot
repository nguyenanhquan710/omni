*** Settings ***
Resource           ../../../../Resources/Environment_Data/Env_Product/${env}.robot
Resource           ../../../../Api/api_lazada.robot
Resource           ../../../../Api/Pos_Online/api_pos.robot
Resource           ../../../../Api/Pos_Online/api_lazada.robot
Resource          ../../../../Api/Pos_Online/api_thiet_lap_hang_hoa_lazada.robot
Resource          ../../../../Web/KiotViet/dang_nhap.robot

*** Variables ***
${button_setting}             //a[@href='#/setting']
${button_setting_channel}     //div[.='Dancer']/parent::td/following-sibling::td//span[@title="Thiết lập tính năng"]
${button_on_auto mapping}     (//span[@class='toggle'])[4]
${popup_warning}              //h3[text()='Lưu ý khi tự động liên kết hàng hóa']
${button_xacnhan}             //button[text()='Xác nhận ']
${button_Save}                //a[@class='btn btn-lg btn-primary btn-icon-left']

*** Keywords ***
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

Lấy thông tin hàng hóa theo ItemId
   [Arguments]       ${channel_id}     ${ItemId}
    ${resp1}    Lấy thông tin hàng hóa trên danh sách liên kết     20         ${channel_id}
    ${Item_id}    get value from json    ${resp1.json()}    $..Data[?(@.ItemId==${ItemId})]
    Log     ${ItemId}

Xóa tất cả hàng hóa đã sao chép trên 1 shop
    [Arguments]    ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    Lấy thông tin cấu hình thiết lập            lazada      ${channel_id}
    Tùy chỉnh đồng bộ mapping hàng hóa          lazada    False
    ${tt_hh}    Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    ${list_item_id}     get value from json   ${tt_hh.json()}     $.Data..ItemId
    ${list_item_sku}     get value from json   ${tt_hh.json()}     $.Data..KvProductSku
    log    ${list_item_sku}
    log     ${list_item_id}
    ${length}    get length     ${list_item_id}
    FOR    ${i}    IN RANGE     ${length}
        run keyword and ignore error    delete product thr api         ${list_item_sku}[${i}]
    END

Kiểm tra hàng hóa sau khi sao chép
    [Arguments]  ${ten_shop}
    ${channel_id}    get lazada channel id thr api   ${ten_shop}
    ${tt_hh}   Lấy thông tin hàng hóa trên danh sách liên kết     50     ${channel_id}
    Log     ${tt_hh}
    ${List_ten_sp_lazada}     get value from json    ${tt_hh.json()}     $.Data..ItemName
    ${List_ten_hh_kv}         get value from json    ${tt_hh.json()}     $.Data..KvProductName
    ${List_sku_hh_lazada}     get value from json    ${tt_hh.json()}     $.Data..ItemSku
    ${list_mahh_kv}           get value from json    ${tt_hh.json()}     $.Data..KvProductSku
    ${length}    get length     ${List_ten_sp_lazada}
    FOR    ${i}    IN RANGE    ${length}
      should be equal as strings    ${List_ten_sp_lazada[${i}]}      ${List_ten_hh_kv[${i}]}
    END
    ${length}    get length      ${List_sku_hh_lazada}
    FOR    ${i}    IN RANGE      ${length}
     should be equal as strings    ${List_sku_hh_lazada[${i}]}      ${list_mahh_kv[${i}]}
    END

Login qua API
    Get BearerToken as suite variable    admin
    #Lấy access token của sàn    lazada
    ${channel_id}     Get lazada channel id thr API     ${lazada_shop2}
    set suite variable    ${channel_id}     ${channel_id}